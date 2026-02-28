require 'rails_helper'

RSpec.describe "Api::V1::AlignedPairs", type: :request do
  let(:alignment) { create(:alignment) }

  describe "GET /api/v1/alignments/:alignment_id/aligned_pairs" do
    let!(:pair1) { create(:aligned_pair, alignment: alignment, position: 0, alignment_type: "1-1") }
    let!(:pair2) { create(:aligned_pair, alignment: alignment, position: 1, alignment_type: "1-2") }
    let!(:pair3) { create(:aligned_pair, alignment: alignment, position: 2, alignment_type: "2-1") }

    it "returns paginated pairs" do
      get "/api/v1/alignments/#{alignment.id}/aligned_pairs"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(3)
    end

    it "filters by type" do
      get "/api/v1/alignments/#{alignment.id}/aligned_pairs", params: { type: "1-2" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
      expect(json[0]["alignment_type"]).to eq("1-2")
    end

    it "filters by category" do
      get "/api/v1/alignments/#{alignment.id}/aligned_pairs", params: { category: "1-1" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end

    it "filters by many-1 category" do
      get "/api/v1/alignments/#{alignment.id}/aligned_pairs", params: { category: "many-1" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
      expect(json[0]["alignment_type"]).to eq("2-1")
    end
  end

  describe "GET /api/v1/aligned_pairs/:id" do
    let(:pair) { create(:aligned_pair, alignment: alignment, position: 0) }
    let(:src_doc) { alignment.document_from }
    let(:tgt_doc) { alignment.document_to }
    let!(:src_sent) { create(:sentence, document: src_doc, position: 0) }
    let!(:tgt_sent) { create(:sentence, document: tgt_doc, position: 0) }
    let!(:ps_from) { create(:pair_sentence, aligned_pair: pair, sentence: src_sent, direction: "from", ordinal: 0) }
    let!(:ps_to) { create(:pair_sentence, aligned_pair: pair, sentence: tgt_sent, direction: "to", ordinal: 0) }

    it "returns pair with sentence breakdown" do
      get "/api/v1/aligned_pairs/#{pair.id}"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["source_sentences"]).to be_present
      expect(json["target_sentences"]).to be_present
    end
  end

  describe "PATCH /api/v1/aligned_pairs/:id" do
    let!(:pair) { create(:aligned_pair, alignment: alignment, position: 0, text_from: "old", text_to: "ancien") }

    it "updates the pair and creates a revision" do
      expect {
        patch "/api/v1/aligned_pairs/#{pair.id}", params: { text_from: "new", change_reason: "manual_edit" }, as: :json
      }.to change(PairRevision, :count).by(1)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["text_from"]).to eq("new")

      revision = PairRevision.last
      expect(revision.text_from_was).to eq("old")
    end
  end

  describe "DELETE /api/v1/aligned_pairs/:id" do
    let!(:pair) { create(:aligned_pair, alignment: alignment, position: 0) }

    it "deletes the pair" do
      expect { delete "/api/v1/aligned_pairs/#{pair.id}" }.to change(AlignedPair, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "GET /api/v1/alignments/:alignment_id/aligned_pairs/search" do
    let!(:pair1) { create(:aligned_pair, alignment: alignment, position: 0, text_from: "hello world", text_to: "bonjour monde") }
    let!(:pair2) { create(:aligned_pair, alignment: alignment, position: 1, text_from: "goodbye", text_to: "au revoir") }

    it "searches by full-text" do
      get "/api/v1/alignments/#{alignment.id}/aligned_pairs/search", params: { q: "hello" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
      expect(json[0]["text_from"]).to eq("hello world")
    end

    it "searches fuzzy with ILIKE" do
      get "/api/v1/alignments/#{alignment.id}/aligned_pairs/search", params: { q: "hell", fuzzy: "true" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end
  end

  describe "POST /api/v1/aligned_pairs/:id/merge_with_next" do
    let!(:pair1) { create(:aligned_pair, alignment: alignment, position: 0, text_from: "Hello.", text_to: "Bonjour.", alignment_type: "1-1") }
    let!(:pair2) { create(:aligned_pair, alignment: alignment, position: 1, text_from: "World.", text_to: "Monde.", alignment_type: "1-1") }

    it "merges two pairs" do
      post "/api/v1/aligned_pairs/#{pair1.id}/merge_with_next"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["text_from"]).to eq("Hello. World.")
      expect(json["text_to"]).to eq("Bonjour. Monde.")
      expect(json["alignment_type"]).to eq("2-2")
      expect(AlignedPair.find_by(id: pair2.id)).to be_nil
    end
  end
end
