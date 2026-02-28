require 'rails_helper'

RSpec.describe "Api::V1::Alignments", type: :request do
  describe "GET /api/v1/alignments" do
    let!(:en_zh) { create(:alignment, lang_from: "en", lang_to: "zh") }
    let!(:en_fr) { create(:alignment, lang_from: "en", lang_to: "fr") }

    it "returns all alignments" do
      get "/api/v1/alignments"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(2)
    end

    it "filters by language pair" do
      get "/api/v1/alignments", params: { lang_from: "en", lang_to: "zh" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
      expect(json[0]["lang_to"]).to eq("zh")
    end
  end

  describe "GET /api/v1/alignments/:id" do
    let(:alignment) { create(:alignment) }

    it "returns the alignment with document info" do
      get "/api/v1/alignments/#{alignment.id}"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["id"]).to eq(alignment.id)
      expect(json["document_from"]).to be_present
      expect(json["document_to"]).to be_present
    end
  end

  describe "DELETE /api/v1/alignments/:id" do
    let!(:alignment) { create(:alignment) }

    it "deletes the alignment" do
      expect { delete "/api/v1/alignments/#{alignment.id}" }.to change(Alignment, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "GET /api/v1/alignments/:id/stats" do
    let(:alignment) { create(:alignment) }
    let!(:pair) { create(:aligned_pair, alignment: alignment, position: 0, alignment_type: "1-1") }

    it "returns stats" do
      get "/api/v1/alignments/#{alignment.id}/stats"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["total_pairs"]).to eq(1)
      expect(json["type_distribution"]).to eq("1-1" => 1)
    end
  end

  describe "GET /api/v1/alignments/:id/export" do
    let(:alignment) { create(:alignment, name: "test") }
    let!(:pair) { create(:aligned_pair, alignment: alignment, position: 0, text_from: "Hello.", text_to: "Bonjour.") }

    it "exports as JSON" do
      get "/api/v1/alignments/#{alignment.id}/export", params: { format_type: "json" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["alignment"]["pairs"]).to be_present
    end

    it "exports as TXT" do
      get "/api/v1/alignments/#{alignment.id}/export", params: { format_type: "txt" }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Hello.\tBonjour.")
    end

    it "exports as TMX" do
      get "/api/v1/alignments/#{alignment.id}/export", params: { format_type: "tmx" }
      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("application/xml")
      expect(response.body).to include("<tmx")
    end
  end
end
