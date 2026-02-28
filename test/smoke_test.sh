#!/bin/bash
# Smoke test: import bertalign-style data, then query the API
set -e

API="http://localhost:3000/api/v1"
PASS=0
FAIL=0

check() {
  local desc="$1" expected="$2" actual="$3"
  if [ "$actual" = "$expected" ]; then
    echo "  ✓ $desc"
    PASS=$((PASS + 1))
  else
    echo "  ✗ $desc (expected: $expected, got: $actual)"
    FAIL=$((FAIL + 1))
  fi
}

echo "============================================================"
echo "Step 1: POST /api/v1/import — bertalign structured format"
echo "============================================================"

RESP=$(curl -s -w "\n%{http_code}" -X POST "$API/import" \
  -H "Content-Type: application/json" \
  -d '{
    "src_lang": "zh",
    "tgt_lang": "en",
    "src_name": "xinganling_zh.txt",
    "tgt_name": "xinganling_en.txt",
    "name": "zh-en xinganling",
    "src_sents": [
      "两年以后，大兴安岭。",
      "林海苍苍莽莽，到处是参天的落叶松。",
      "山溪一路叮叮咚咚，奔流而去。",
      "溪边开满了野花。",
      "远处传来了鸟鸣声。"
    ],
    "tgt_sents": [
      "Two years later, the Greater Khingan Mountains.",
      "The forests were vast and boundless, filled with towering larches.",
      "A mountain stream babbled along, rushing onward.",
      "Wild flowers bloomed by the stream.",
      "Birdsong could be heard in the distance."
    ],
    "alignment_result": [
      {"src_indices": [0], "tgt_indices": [0]},
      {"src_indices": [1], "tgt_indices": [1]},
      {"src_indices": [2, 3], "tgt_indices": [2, 3]},
      {"src_indices": [4], "tgt_indices": [4]}
    ]
  }')

HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')

check "import returns 201" "201" "$HTTP_CODE"

ALIGNMENT_ID=$(echo "$BODY" | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])")
PAIRS_COUNT=$(echo "$BODY" | python3 -c "import sys,json; print(json.load(sys.stdin)['aligned_pairs_count'])")
check "alignment created with 4 pairs" "4" "$PAIRS_COUNT"
echo "  → alignment_id=$ALIGNMENT_ID"
echo

echo "============================================================"
echo "Step 2: GET aligned pairs"
echo "============================================================"

RESP=$(curl -s -w "\n%{http_code}" "$API/alignments/$ALIGNMENT_ID/aligned_pairs")
HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')

check "aligned_pairs returns 200" "200" "$HTTP_CODE"

COUNT=$(echo "$BODY" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "returns 4 pairs" "4" "$COUNT"

TYPE_2_2=$(echo "$BODY" | python3 -c "import sys,json; pairs=json.load(sys.stdin); print([p['alignment_type'] for p in pairs if p['position']==2][0])")
check "pair at position 2 is type 2-2" "2-2" "$TYPE_2_2"

echo "$BODY" | python3 -c "
import sys, json
pairs = json.load(sys.stdin)
for p in pairs:
    print(f\"  [{p['position']}] ({p['alignment_type']}) {p['text_from']!r} ↔ {p['text_to']!r}\")
"
echo

echo "============================================================"
echo "Step 3: Filter by type"
echo "============================================================"

RESP=$(curl -s "$API/alignments/$ALIGNMENT_ID/aligned_pairs?type=1-1")
COUNT=$(echo "$RESP" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "type=1-1 filter returns 3 pairs" "3" "$COUNT"

RESP=$(curl -s "$API/alignments/$ALIGNMENT_ID/aligned_pairs?category=many-many")
COUNT=$(echo "$RESP" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "category=many-many returns 1 pair" "1" "$COUNT"
echo

echo "============================================================"
echo "Step 4: Search"
echo "============================================================"

RESP=$(curl -s "$API/alignments/$ALIGNMENT_ID/aligned_pairs/search?q=mountain")
COUNT=$(echo "$RESP" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "full-text search 'mountain' finds results" "True" "$([ "$COUNT" -gt 0 ] && echo True || echo False)"

RESP=$(curl -s "$API/alignments/$ALIGNMENT_ID/aligned_pairs/search?q=mount&fuzzy=true")
COUNT=$(echo "$RESP" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "fuzzy search 'mount' finds results" "True" "$([ "$COUNT" -gt 0 ] && echo True || echo False)"

RESP=$(curl -s "$API/alignments/$ALIGNMENT_ID/aligned_pairs/search?q=大兴安岭")
COUNT=$(echo "$RESP" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "full-text search '大兴安岭' finds results" "True" "$([ "$COUNT" -gt 0 ] && echo True || echo False)"
echo

echo "============================================================"
echo "Step 5: Stats"
echo "============================================================"

RESP=$(curl -s -w "\n%{http_code}" "$API/alignments/$ALIGNMENT_ID/stats")
HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')

check "stats returns 200" "200" "$HTTP_CODE"
TOTAL=$(echo "$BODY" | python3 -c "import sys,json; print(json.load(sys.stdin)['total_pairs'])")
check "total_pairs is 4" "4" "$TOTAL"
echo "$BODY" | python3 -m json.tool
echo

echo "============================================================"
echo "Step 6: Export (JSON, TXT, TMX)"
echo "============================================================"

RESP=$(curl -s -w "\n%{http_code}" "$API/alignments/$ALIGNMENT_ID/export?format_type=json")
HTTP_CODE=$(echo "$RESP" | tail -1)
check "JSON export returns 200" "200" "$HTTP_CODE"

RESP=$(curl -s -w "\n%{http_code}" "$API/alignments/$ALIGNMENT_ID/export?format_type=txt")
HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')
check "TXT export returns 200" "200" "$HTTP_CODE"
echo "  TXT preview: $(echo "$BODY" | head -2)"

RESP=$(curl -s -w "\n%{http_code}" "$API/alignments/$ALIGNMENT_ID/export?format_type=tmx")
HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')
check "TMX export returns 200" "200" "$HTTP_CODE"
HAS_TMX=$(echo "$BODY" | grep -c '<tmx' || true)
check "TMX contains <tmx> tag" "True" "$([ "$HAS_TMX" -gt 0 ] && echo True || echo False)"
echo

echo "============================================================"
echo "Step 7: Edit a pair (creates revision)"
echo "============================================================"

PAIR_ID=$(curl -s "$API/alignments/$ALIGNMENT_ID/aligned_pairs" | python3 -c "import sys,json; print(json.load(sys.stdin)[0]['id'])")

RESP=$(curl -s -w "\n%{http_code}" -X PATCH "$API/aligned_pairs/$PAIR_ID" \
  -H "Content-Type: application/json" \
  -d '{"text_to": "Two years later, Greater Khingan.", "change_reason": "manual_edit"}')
HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')

check "PATCH returns 200" "200" "$HTTP_CODE"
NEW_TEXT=$(echo "$BODY" | python3 -c "import sys,json; print(json.load(sys.stdin)['text_to'])")
check "text_to updated" "Two years later, Greater Khingan." "$NEW_TEXT"
echo

echo "============================================================"
echo "Step 8: Merge two pairs"
echo "============================================================"

# Get pairs at position 0 and 1 (they should exist)
PAIR_IDS=$(curl -s "$API/alignments/$ALIGNMENT_ID/aligned_pairs" | python3 -c "
import sys,json
pairs = json.load(sys.stdin)
for p in sorted(pairs, key=lambda x: x['position']):
    print(p['id'], p['position'], p['alignment_type'])
")
echo "  Before merge:"
echo "$PAIR_IDS" | while read id pos typ; do echo "    id=$id pos=$pos type=$typ"; done

FIRST_ID=$(echo "$PAIR_IDS" | head -1 | awk '{print $1}')

RESP=$(curl -s -w "\n%{http_code}" -X POST "$API/aligned_pairs/$FIRST_ID/merge_with_next")
HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')

check "merge_with_next returns 200" "200" "$HTTP_CODE"
MERGED_TYPE=$(echo "$BODY" | python3 -c "import sys,json; print(json.load(sys.stdin)['alignment_type'])")
check "merged pair type is 2-2" "2-2" "$MERGED_TYPE"

REMAINING=$(curl -s "$API/alignments/$ALIGNMENT_ID/aligned_pairs" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "3 pairs remain after merge" "3" "$REMAINING"
echo

echo "============================================================"
echo "Step 9: Global search across alignments"
echo "============================================================"

RESP=$(curl -s -w "\n%{http_code}" "$API/search?q=mountain")
HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')

check "global search returns 200" "200" "$HTTP_CODE"
COUNT=$(echo "$BODY" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "global search finds results" "True" "$([ "$COUNT" -gt 0 ] && echo True || echo False)"
echo

echo "============================================================"
echo "Step 10: Documents and sentences"
echo "============================================================"

RESP=$(curl -s "$API/documents?lang=zh")
COUNT=$(echo "$RESP" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "documents filtered by lang=zh returns 1" "1" "$COUNT"

DOC_ID=$(echo "$RESP" | python3 -c "import sys,json; print(json.load(sys.stdin)[0]['id'])")
RESP=$(curl -s "$API/documents/$DOC_ID/sentences")
COUNT=$(echo "$RESP" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
check "zh document has 5 sentences" "5" "$COUNT"
echo

echo "============================================================"
echo "Step 11: Text format import"
echo "============================================================"

RESP=$(curl -s -w "\n%{http_code}" -X POST "$API/import" \
  -H "Content-Type: application/json" \
  -d '{
    "src_lang": "en",
    "tgt_lang": "ja",
    "src_name": "test_en.txt",
    "tgt_name": "test_ja.txt",
    "name": "en-ja text format test",
    "src_sents": ["Hello.", "How are you?", "Goodbye."],
    "tgt_sents": ["こんにちは。", "お元気ですか？", "さようなら。"],
    "alignment_text": "[0]:[0]\n[1]:[1]\n[2]:[2]"
  }')
HTTP_CODE=$(echo "$RESP" | tail -1)
BODY=$(echo "$RESP" | sed '$d')

check "text format import returns 201" "201" "$HTTP_CODE"
PAIRS_COUNT=$(echo "$BODY" | python3 -c "import sys,json; print(json.load(sys.stdin)['aligned_pairs_count'])")
check "text format produces 3 pairs" "3" "$PAIRS_COUNT"
echo

echo "============================================================"
echo "RESULTS: $PASS passed, $FAIL failed"
echo "============================================================"

[ "$FAIL" -eq 0 ] && exit 0 || exit 1
