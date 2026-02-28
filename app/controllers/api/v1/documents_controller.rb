module Api
  module V1
    class DocumentsController < BaseController
      def index
        docs = Document.all
        docs = docs.where(lang: params[:lang]) if params[:lang].present?
        docs = docs.order(:created_at).page(params[:page]).per(params[:per_page] || 25)
        render json: DocumentSerializer.new(docs).serialize
      end

      def show
        doc = Document.find(params[:id])
        render json: DocumentSerializer.new(doc).serialize
      end

      def destroy
        doc = Document.find(params[:id])
        doc.destroy!
        head :no_content
      end
    end
  end
end
