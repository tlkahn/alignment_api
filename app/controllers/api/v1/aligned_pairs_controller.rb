module Api
  module V1
    class AlignedPairsController < BaseController
      def index
        alignment = Alignment.find(params[:alignment_id])
        pairs = alignment.aligned_pairs.order(:position)
        pairs = pairs.by_type(params[:type]) if params[:type].present?
        pairs = filter_by_category(pairs) if params[:category].present?
        pairs = pairs.page(params[:page]).per(params[:per_page] || 50)
        render json: AlignedPairSerializer.new(pairs).serialize
      end

      def show
        pair = AlignedPair.includes(:source_sentences, :target_sentences).find(params[:id])
        render json: AlignedPairDetailSerializer.new(pair).serialize
      end

      def update
        pair = AlignedPair.find(params[:id])
        pair.change_reason = params[:change_reason] || "manual_edit"
        pair.update!(pair_params)
        render json: AlignedPairSerializer.new(pair).serialize
      end

      def destroy
        pair = AlignedPair.find(params[:id])
        pair.destroy!
        head :no_content
      end

      def search
        alignment = Alignment.find(params[:alignment_id])
        pairs = alignment.aligned_pairs.order(:position)

        if params[:q].present?
          pairs = if params[:fuzzy] == "true"
                    pairs.search_fuzzy(params[:q])
                  else
                    pairs.search_text(params[:q])
                  end
        end

        pairs = pairs.page(params[:page]).per(params[:per_page] || 50)
        render json: AlignedPairSerializer.new(pairs).serialize
      end

      def merge_with_next
        pair = AlignedPair.find(params[:id])
        next_pair = pair.alignment.aligned_pairs.find_by!(position: pair.position + 1)

        ActiveRecord::Base.transaction do
          pair.change_reason = "merge"
          pair.update!(
            text_from: "#{pair.text_from} #{next_pair.text_from}",
            text_to: "#{pair.text_to} #{next_pair.text_to}",
            alignment_type: compute_merged_type(pair, next_pair)
          )

          next_pair.pair_sentences.each do |ps|
            new_ordinal = pair.pair_sentences.where(direction: ps.direction).maximum(:ordinal).to_i + 1
            ps.update!(aligned_pair: pair, ordinal: new_ordinal)
          end

          next_pair.destroy!

          pair.alignment.aligned_pairs.where("position > ?", next_pair.position).order(:position).each do |p|
            p.update_columns(position: p.position - 1)
          end
        end

        render json: AlignedPairDetailSerializer.new(pair.reload).serialize
      end

      private

      def pair_params
        params.permit(:text_from, :text_to, :alignment_type)
      end

      def filter_by_category(pairs)
        case params[:category]
        when "1-1" then pairs.one_to_one
        when "1-many" then pairs.one_to_many
        when "many-1" then pairs.many_to_one
        when "many-many" then pairs.many_to_many
        else pairs
        end
      end

      def compute_merged_type(pair, next_pair)
        src_count = pair.alignment_type.split("-")[0].to_i + next_pair.alignment_type.split("-")[0].to_i
        tgt_count = pair.alignment_type.split("-")[1].to_i + next_pair.alignment_type.split("-")[1].to_i
        "#{src_count}-#{tgt_count}"
      end
    end
  end
end
