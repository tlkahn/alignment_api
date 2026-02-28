require 'rails_helper'

RSpec.describe "Api::V1::Search", type: :request do
  let(:en_fr) { create(:alignment, lang_from: "en", lang_to: "fr") }
  let(:en_zh) { create(:alignment, lang_from: "en", lang_to: "zh") }
  let!(:pair1) { create(:aligned_pair, alignment: en_fr, position: 0, text_from: "hello", text_to: "bonjour", alignment_type: "1-1") }
  let!(:pair2) { create(:aligned_pair, alignment: en_zh, position: 0, text_from: "hello", text_to: "你好", alignment_type: "1-1") }
  let!(:pair3) { create(:aligned_pair, alignment: en_fr, position: 1, text_from: "goodbye", text_to: "au revoir", alignment_type: "1-2") }

  describe "GET /api/v1/search" do
    it "searches across all alignments" do
      get "/api/v1/search", params: { q: "hello" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(2)
    end

    it "filters by language pair" do
      get "/api/v1/search", params: { q: "hello", lang_from: "en", lang_to: "fr" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end

    it "filters by alignment type" do
      get "/api/v1/search", params: { q: "hello", type: "1-1" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(2)
    end
  end
end
