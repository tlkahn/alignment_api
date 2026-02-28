module Api
  module V1
    class SentencesController < BaseController
      def index
        doc = Document.find(params[:document_id])
        sentences = doc.sentences.order(:position).page(params[:page]).per(params[:per_page] || 50)
        render json: SentenceSerializer.new(sentences).serialize
      end
    end
  end
end
