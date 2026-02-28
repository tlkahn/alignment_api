require 'rails_helper'

RSpec.describe "Api::V1::Documents", type: :request do
  describe "GET /api/v1/documents" do
    let!(:en_doc) { create(:document, lang: "en") }
    let!(:zh_doc) { create(:document, lang: "zh") }

    it "returns all documents" do
      get "/api/v1/documents"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(2)
    end

    it "filters by lang" do
      get "/api/v1/documents", params: { lang: "en" }
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
      expect(json[0]["lang"]).to eq("en")
    end
  end

  describe "GET /api/v1/documents/:id" do
    let(:doc) { create(:document) }

    it "returns the document" do
      get "/api/v1/documents/#{doc.id}"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["id"]).to eq(doc.id)
    end

    it "returns 404 for non-existent document" do
      get "/api/v1/documents/999999"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /api/v1/documents/:id" do
    let!(:doc) { create(:document) }

    it "deletes the document" do
      expect { delete "/api/v1/documents/#{doc.id}" }.to change(Document, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end
end
