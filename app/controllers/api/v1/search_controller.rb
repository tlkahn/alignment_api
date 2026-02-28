module Api
  module V1
    class SearchController < BaseController
      def index
        pairs = AlignedPair.joins(:alignment).order("aligned_pairs.created_at DESC")

        if params[:lang_from].present? && params[:lang_to].present?
          pairs = pairs.where(alignments: { lang_from: params[:lang_from], lang_to: params[:lang_to] })
        end

        pairs = pairs.by_type(params[:type]) if params[:type].present?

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
    end
  end
end
