module Api
  module V1
    class AlignmentsController < BaseController
      def index
        alignments = Alignment.includes(:document_from, :document_to)
        alignments = alignments.for_language_pair(params[:lang_from], params[:lang_to]) if params[:lang_from].present? && params[:lang_to].present?
        alignments = alignments.order(:created_at).page(params[:page]).per(params[:per_page] || 25)
        render json: AlignmentSerializer.new(alignments).serialize
      end

      def show
        alignment = Alignment.includes(:document_from, :document_to).find(params[:id])
        render json: AlignmentSerializer.new(alignment).serialize
      end

      def destroy
        alignment = Alignment.find(params[:id])
        alignment.destroy!
        head :no_content
      end

      def stats
        alignment = Alignment.find(params[:id])
        render json: AlignmentStatsService.call(alignment)
      end

      def export
        alignment = Alignment.find(params[:id])
        format_type = params[:format_type] || "json"
        result = AlignmentExportService.call(alignment, format_type: format_type)

        case format_type
        when "tmx"
          send_data result, type: "application/xml", filename: "#{alignment.name}.tmx"
        when "txt"
          send_data result, type: "text/plain", filename: "#{alignment.name}.txt"
        else
          render json: JSON.parse(result)
        end
      end
    end
  end
end
