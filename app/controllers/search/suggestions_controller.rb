# frozen_string_literal: true

module Search
  # Turbo Frame endpoint for the navbar instant-search overlay.
  class SuggestionsController < ApplicationController
    include Fictions::CatalogIncludeEighteenPreference

    RATE_LIMIT_STORE = ActiveSupport::Cache::MemoryStore.new(size: 4.megabytes)
    # Rendered frames per process. Keys carry everything the result depends on (18+, tags, content filter).
    RESULT_CACHE = ActiveSupport::Cache::MemoryStore.new(size: 16.megabytes)
    RESULT_TTL = 60.seconds

    rate_limit to: 60, within: 1.minute, by: -> { client_ip }, store: RATE_LIMIT_STORE, only: :index

    before_action :resolve_catalog_include_eighteen, only: :index

    def index
      @query = params[:q].to_s.strip
      return render_empty_state if @query.length < Fictions::Search::MIN_QUERY_LENGTH

      html = RESULT_CACHE.fetch(result_cache_key, expires_in: RESULT_TTL) { build_result_html }
      render html: html, layout: false
    end

    private

    def build_result_html
      @result = Search::OverlaySuggestions.call(
        query: @query,
        fiction_scope: overlay_fiction_scope,
        explicit_tags: catalog_explicit_tags?,
        check_hidden_eighteen: show_hidden_eighteen_hint?
      )
      Search::EmptyQueryLog.record(@query) if @result.empty?
      render_to_string(:index, layout: false)
    end

    def result_cache_key
      [
        'search/suggestions/v1', @query.downcase, catalog_include_eighteen?, catalog_explicit_tags?,
        current_content_filter.fingerprint
      ].join('|')
    end

    def render_empty_state
      @recent_fictions = recent_ranobe.to_a
      ActiveRecord::Associations::Preloader.new(
        records: @recent_fictions, associations: { cover_attachment: :blob }
      ).call
      @popular_tags = FictionTags::CatalogFacet.visible(explicit: catalog_explicit_tags?)
                                               .where('fictions_count > 0')
                                               .order(fictions_count: :desc, name: :asc)
                                               .limit(8)
                                               .to_a
      render :empty_state, layout: false
    end

    def overlay_fiction_scope
      base = catalog_include_eighteen? ? Fiction.all : Fiction.not_eighteen
      current_content_filter.apply(base)
    end

    def catalog_explicit_tags?
      catalog_include_eighteen? && !current_content_filter.hides_eighteen?
    end

    def show_hidden_eighteen_hint?
      !catalog_include_eighteen? && !current_content_filter.hides_eighteen?
    end
  end
end
