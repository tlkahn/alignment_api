require 'rails_helper'

RSpec.describe "Api::V1::Sentences", type: :request do
  describe "GET /api/v1/documents/:document_id/sentences" do
    let(:doc) { create(:document) }
    let!(:s1) { create(:sentence, document: doc, position: 0, text: "First.") }
    let!(:s2) { create(:sentence, document: doc, position: 1, text: "Second.") }

    it "returns paginated sentences in position order" do
      get "/api/v1/documents/#{doc.id}/sentences"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(2)
      expect(json[0]["position"]).to eq(0)
      expect(json[1]["position"]).to eq(1)
    end
  end
end
