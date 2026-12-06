# frozen_string_literal: true

module Search
  # Searchkick query builders and OpenSearch error handling for SearchController#index.
  module IndexSearchBuilders
    extend ActiveSupport::Concern

    OPENSEARCH_CONNECTION_ERRORS = [
      Faraday::Error,
      Errno::ECONNREFUSED,
      SocketError,
      Timeout::Error,
      OpenSearch::Transport::Transport::Error
    ].freeze

    private

    def fiction_search
      Fiction.pagy_searchkick(params[:search], **fiction_search_options).includes(cover_attachment: :blob)
    end

    def fiction_search_options
      where = fiction_search_where
      { fields: Fiction::SEARCH_FIELDS }.tap { |options| options[:where] = where if where.present? }
    end

    # 18+ stays out of search until «Показувати 18+» is on in the Сховище (same switch, same session flag).
    # A reader whose own content filter already caps the rating gets no extra cap.
    def fiction_search_where
      where = current_content_filter.searchkick_where
      return where unless adult_hidden_in_search?

      adult_cap = { content_rating: { lte: Fiction.content_ratings[:sixteen] } }
      where.blank? ? adult_cap : { _and: [where, adult_cap] }
    end

    def adult_hidden_in_search?
      !catalog_include_eighteen? && !current_content_filter.hides_eighteen?
    end

    # Only guests get the explanation notice. Signed-in readers use the Сховище switch, as they always have.
    def guest_adult_hidden?
      !user_signed_in? && !catalog_include_eighteen?
    end

    def publication_search
      Publication.pagy_searchkick(
        params[:search],
        fields: ['tags^10', 'title^5', 'description'],
        boost_by_recency: { created_at: { scale: '7d', decay: 0.9 } }
      ).includes(cover_attachment: :blob)
    end

    def video_search
      YoutubeVideo.pagy_searchkick(
        params[:search],
        fields: ['title^2', 'description', 'tags'],
        boost_by_recency: { published_at: { scale: '7d', decay: 0.9 } }
      )
    end

    def pagy_searchkick_for(search_args, limit:)
      pagy_searchkick(search_args, limit: limit, limit_extra: false)
    rescue *OPENSEARCH_CONNECTION_ERRORS => e
      Rails.logger.warn("[search] OpenSearch unavailable: #{e.class}: #{e.message}")
      @search_unavailable = true
      [empty_search_pagy(limit), []]
    end

    def empty_search_pagy(limit)
      Pagy.new(count: 0, page: params[:page] || 1, limit: [limit, 1].max)
    end
  end
end
