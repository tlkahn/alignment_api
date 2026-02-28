require 'rails_helper'

RSpec.describe BertalignImportService do
  let(:src_sents) { ["Hello.", "How are you?", "I am fine."] }
  let(:tgt_sents) { ["Bonjour.", "Comment allez-vous?", "Je vais bien."] }

  describe "structured format" do
    let(:params) do
      {
        src_lang: "en",
        tgt_lang: "fr",
        src_name: "source.txt",
        tgt_name: "target.txt",
        name: "en-fr alignment",
        src_sents: src_sents,
        tgt_sents: tgt_sents,
        alignment_result: [
          { src_indices: [0], tgt_indices: [0] },
          { src_indices: [1], tgt_indices: [1, 2] },
          { src_indices: [2], tgt_indices: [2] }
        ]
      }
    end

    it "creates two documents" do
      expect { BertalignImportService.call(params) }.to change(Document, :count).by(2)
    end

    it "creates sentences for both documents" do
      BertalignImportService.call(params)
      src_doc = Document.find_by(lang: "en")
      tgt_doc = Document.find_by(lang: "fr")
      expect(src_doc.sentences.count).to eq(3)
      expect(tgt_doc.sentences.count).to eq(3)
    end

    it "creates an alignment record" do
      result = BertalignImportService.call(params)
      expect(result).to be_a(Alignment)
      expect(result.lang_from).to eq("en")
      expect(result.lang_to).to eq("fr")
      expect(result.model_info).to eq("bertalign")
    end

    it "creates aligned pairs with correct count" do
      result = BertalignImportService.call(params)
      expect(result.aligned_pairs.count).to eq(3)
    end

    it "computes alignment_type correctly" do
      result = BertalignImportService.call(params)
      pairs = result.aligned_pairs.order(:position)
      expect(pairs[0].alignment_type).to eq("1-1")
      expect(pairs[1].alignment_type).to eq("1-2")
      expect(pairs[2].alignment_type).to eq("1-1")
    end

    it "denormalizes text_from and text_to" do
      result = BertalignImportService.call(params)
      pairs = result.aligned_pairs.order(:position)
      expect(pairs[0].text_from).to eq("Hello.")
      expect(pairs[0].text_to).to eq("Bonjour.")
      expect(pairs[1].text_from).to eq("How are you?")
      expect(pairs[1].text_to).to eq("Comment allez-vous? Je vais bien.")
    end

    it "creates pair_sentences linking to original sentences" do
      result = BertalignImportService.call(params)
      pair = result.aligned_pairs.order(:position).second
      expect(pair.pair_sentences.where(direction: "from").count).to eq(1)
      expect(pair.pair_sentences.where(direction: "to").count).to eq(2)
    end
  end

  describe "text format" do
    let(:params) do
      {
        src_lang: "en",
        tgt_lang: "fr",
        src_name: "source.txt",
        tgt_name: "target.txt",
        name: "en-fr alignment",
        src_sents: src_sents,
        tgt_sents: tgt_sents,
        alignment_text: "[0]:[0]\n[1]:[1, 2]\n[2]:[2]"
      }
    end

    it "parses text format and creates pairs" do
      result = BertalignImportService.call(params)
      expect(result.aligned_pairs.count).to eq(3)
      pairs = result.aligned_pairs.order(:position)
      expect(pairs[1].alignment_type).to eq("1-2")
    end
  end

  describe "many-to-many alignment types" do
    let(:params) do
      {
        src_lang: "en",
        tgt_lang: "fr",
        src_name: "source.txt",
        tgt_name: "target.txt",
        name: "test",
        src_sents: ["A.", "B.", "C."],
        tgt_sents: ["X.", "Y.", "Z."],
        alignment_result: [
          { src_indices: [0, 1], tgt_indices: [0, 1, 2] }
        ]
      }
    end

    it "computes 2-3 alignment type" do
      result = BertalignImportService.call(params)
      expect(result.aligned_pairs.first.alignment_type).to eq("2-3")
    end

    it "joins source sentences with space" do
      result = BertalignImportService.call(params)
      expect(result.aligned_pairs.first.text_from).to eq("A. B.")
    end
  end

  describe "transaction rollback" do
    let(:params) do
      {
        src_lang: "en",
        tgt_lang: "fr",
        src_name: "source.txt",
        tgt_name: "target.txt",
        name: "test",
        src_sents: src_sents,
        tgt_sents: tgt_sents,
        alignment_result: [
          { src_indices: [0], tgt_indices: [99] } # out of bounds
        ]
      }
    end

    it "rolls back everything on error" do
      expect {
        BertalignImportService.call(params) rescue nil
      }.not_to change(Document, :count)
    end
  end
end
