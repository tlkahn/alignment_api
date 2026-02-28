require 'rails_helper'

RSpec.describe "Api::V1::Imports", type: :request do
  describe "POST /api/v1/import" do
    let(:valid_params) do
      {
        src_lang: "en",
        tgt_lang: "fr",
        src_name: "source.txt",
        tgt_name: "target.txt",
        name: "test alignment",
        src_sents: ["Hello.", "World."],
        tgt_sents: ["Bonjour.", "Le monde."],
        alignment_result: [
          { src_indices: [0], tgt_indices: [0] },
          { src_indices: [1], tgt_indices: [1] }
        ]
      }
    end

    it "creates an alignment and returns 201" do
      post "/api/v1/import", params: valid_params, as: :json
      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("test alignment")
      expect(json["aligned_pairs_count"]).to eq(2)
    end

    it "creates documents and sentences" do
      expect {
        post "/api/v1/import", params: valid_params, as: :json
      }.to change(Document, :count).by(2).and change(Sentence, :count).by(4)
    end

    context "with text format" do
      let(:text_params) do
        valid_params.except(:alignment_result).merge(
          alignment_text: "[0]:[0]\n[1]:[1]"
        )
      end

      it "parses text format" do
        post "/api/v1/import", params: text_params, as: :json
        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["aligned_pairs_count"]).to eq(2)
      end
    end
  end
end
