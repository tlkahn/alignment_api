module Api
  module V1
    class ImportsController < BaseController
      def create
        alignment = BertalignImportService.call(import_params)
        render json: AlignmentSerializer.new(alignment.reload).serialize, status: :created
      end

      private

      def import_params
        params.permit(
          :src_lang, :tgt_lang, :src_name, :tgt_name, :name, :alignment_text, :model_info,
          src_sents: [], tgt_sents: [],
          alignment_result: [:src_indices, :tgt_indices, src_indices: [], tgt_indices: []],
          metadata: {}
        ).to_h.deep_symbolize_keys
      end
    end
  end
end
