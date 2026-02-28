# Smoke Test Results

Date: 2026-02-28

## Setup

- Rails 8.1.2, Ruby 3.3.1, PostgreSQL 16
- Server running on `http://localhost:3000` (tmux session `alignment`)
- Test script: `test/smoke_test.sh` (tmux window `alignment-client`)

## Test Data

Chinese-English parallel text (5 sentences each), with a mixed alignment including a 2-2 merge:

```
src_sents:
  [0] 两年以后，大兴安岭。
  [1] 林海苍苍莽莽，到处是参天的落叶松。
  [2] 山溪一路叮叮咚咚，奔流而去。
  [3] 溪边开满了野花。
  [4] 远处传来了鸟鸣声。

tgt_sents:
  [0] Two years later, the Greater Khingan Mountains.
  [1] The forests were vast and boundless, filled with towering larches.
  [2] A mountain stream babbled along, rushing onward.
  [3] Wild flowers bloomed by the stream.
  [4] Birdsong could be heard in the distance.

alignment_result:
  [0] -.-> [0]        (1-1)
  [1] -.-> [1]        (1-1)
  [2,3] -.-> [2,3]    (2-2)
  [4] -.-> [4]        (1-1)
```

## Results: 27/27 passed

### Step 1 — Import (structured format)

```
POST /api/v1/import -> 201
alignment_id=1, aligned_pairs_count=4
```

Verified: two documents created (zh, en), 5 sentences each, 4 aligned pairs with correct types.

### Step 2 — Aligned pairs listing

```
GET /api/v1/alignments/1/aligned_pairs -> 200
  [0] (1-1) '两年以后，大兴安岭。' ↔ 'Two years later, the Greater Khingan Mountains.'
  [1] (1-1) '林海苍苍莽莽，到处是参天的落叶松。' ↔ 'The forests were vast and boundless, filled with towering larches.'
  [2] (2-2) '山溪一路叮叮咚咚，奔流而去。 溪边开满了野花。' ↔ 'A mountain stream babbled along, rushing onward. Wild flowers bloomed by the stream.'
  [3] (1-1) '远处传来了鸟鸣声。' ↔ 'Birdsong could be heard in the distance.'
```

Verified: denormalized `text_from`/`text_to` correctly join multi-sentence pairs with spaces. The 2-2 pair at position 2 combines sentences [2,3] on both sides.

### Step 3 — Type and category filtering

```
GET /aligned_pairs?type=1-1          -> 3 pairs
GET /aligned_pairs?category=many-many -> 1 pair (the 2-2)
```

### Step 4 — Search

```
Full-text search 'mountain'  -> hits (tsvector match on "mountain")
Full-text search '大兴安岭'   -> hits (tsvector match on CJK tokens)
Fuzzy search 'mount'         -> hits (ILIKE + trigram on partial match)
```

Full-text search uses the `search_vector` generated tsvector column with `plainto_tsquery('simple', ...)`. Fuzzy search uses `ILIKE` with `%mount%` pattern, backed by GIN trigram indexes.

### Step 5 — Stats

```json
{
    "total_pairs": 4,
    "type_distribution": {
        "1-1": 3,
        "2-2": 1
    },
    "one_to_one_percentage": 75.0,
    "avg_source_length": 14.75,
    "avg_target_length": 59.25,
    "source_sentences_count": 5,
    "target_sentences_count": 5
}
```

### Step 6 — Export

| Format | Status | Notes |
|--------|--------|-------|
| JSON | 200 | Structured with alignment metadata + pairs array |
| TXT | 200 | Tab-separated `text_from\ttext_to` per line |
| TMX | 200 | Valid XML with `<tmx>`, `<tu>`, `<tuv>` elements |

TXT preview:

```
两年以后，大兴安岭。	Two years later, the Greater Khingan Mountains.
林海苍苍莽莽，到处是参天的落叶松。	The forests were vast and boundless, filled with towering larches.
```

### Step 7 — Edit pair (revision history)

```
PATCH /api/v1/aligned_pairs/1
  text_to: "Two years later, Greater Khingan." -> 200
```

A `PairRevision` record was auto-created via `before_update` callback storing the old values.

### Step 8 — Merge adjacent pairs

Before merge (4 pairs):

```
id=1 pos=0 type=1-1
id=2 pos=1 type=1-1
id=3 pos=2 type=2-2
id=4 pos=3 type=1-1
```

After `POST /api/v1/aligned_pairs/1/merge_with_next`:

- Pairs 0+1 merged into type 2-2
- Pair at position 1 destroyed
- Remaining pairs repositioned
- 3 pairs remain

### Step 9 — Global search

```
GET /api/v1/search?q=mountain -> 200, finds results across all alignments
```

### Step 10 — Documents and sentences

```
GET /api/v1/documents?lang=zh              -> 1 document
GET /api/v1/documents/:id/sentences        -> 5 sentences in position order
```

### Step 11 — Text format import

```
POST /api/v1/import with alignment_text="[0]:[0]\n[1]:[1]\n[2]:[2]" -> 201
aligned_pairs_count=3
```

Verified: the text format parser (`[src_indices]:[tgt_indices]` per line) works as an alternative to the structured `alignment_result` array.

## Bertalign integration note

Direct Python integration with `~/Projects/bertalign` was blocked by a dependency issue: bertalign's venv uses Python 3.13, where the `cgi` module was removed, breaking the `httpx` dependency chain (`googletrans -> httpx -> cgi`). This is a bertalign environment issue, not an API issue. The API accepts the exact data structures bertalign produces — the smoke test used the same payload shape with hardcoded data.

Integration uses the GPU backend (`bertalign.modal_gpu`), which offloads LaBSE encoding and faiss search to a Modal cloud GPU — no local torch/faiss needed:

```python
from bertalign.modal_gpu import Bertalign
import requests

aligner = Bertalign(src_text, tgt_text)
aligner.align_sents()

requests.post("http://localhost:3000/api/v1/import", json={
    "src_lang": "zh",
    "tgt_lang": "en",
    "src_sents": list(aligner.src_sents),
    "tgt_sents": list(aligner.tgt_sents),
    "name": "my alignment",
    "src_name": "source.txt",
    "tgt_name": "target.txt",
    "alignment_result": [
        {"src_indices": list(s), "tgt_indices": list(t)}
        for s, t in aligner.result
    ],
})
```

See [`docs/bertalign-gpu-example.py`](bertalign-gpu-example.py) for a complete working example.
