# frozen_string_literal: true

# Paginated fiction browse lists (alphabetical index with filters and Turbo updates).
class FictionListsController < ApplicationController
  include Fictions::CatalogIncludeEighteenPreference
  include Fictions::GuestAlphabeticalCaching

  helper Fictions::ListPaginationHelper
  helper Fictions::CatalogTagFilterHelper
  helper Fictions::ShowCacheHelper
  helper_method :catalog_explicit_tags?, :guest_adult_hidden?

  before_action :pokemon_appearance, only: [:alphabetical], unless: :guest_alphabetical_request?
  before_action :resolve_catalog_include_eighteen, only: [:alphabetical]
  after_action :set_guest_alphabetical_cache_headers, only: :alphabetical

  def alphabetical
    return if serve_fresh_guest_alphabetical?

    load_alphabetical_list

    if turbo_frame_request_id == 'fiction-list-page'
      return render partial: 'fiction_lists/dynamic_content', locals: list_locals
    end

    respond_to do |format|
      format.html
      format.turbo_stream { render_fictions_list }
    end
  end

  private

  def load_alphabetical_list
    @pagy, @fictions = paginated_fictions
    @explicit_hidden_genre = explicit_hidden_genre?
    @hidden_eighteen_search = hidden_eighteen_search_matches?
  end

  def catalog_query_params
    q = params[:q].is_a?(String) ? params[:q] : nil
    has_query = q.to_s.strip.length >= Fictions::Search::MIN_QUERY_LENGTH
    Fictions::ListFilters.permit_for_query(params).merge(
      q: q,
      sort: FictionListQueryBuilder.normalize_sort(params[:sort], has_query: has_query)
    )
  end

  def paginated_fictions
    builder = FictionListQueryBuilder.new(catalog_scope, catalog_query_params, catalog_explicit_tags?)
    pagy_obj, records = pagy(builder.call(includes: [{ cover_attachment: :blob }]), limit: 24)
    @search_matched_ids = builder.search_matched_ids
    [pagy_obj, records.load]
  end

  def hidden_eighteen_search_matches?
    return false if catalog_include_eighteen? || current_content_filter.hides_eighteen?

    query = params[:q].to_s.strip
    return false if query.length < Fictions::Search::MIN_QUERY_LENGTH

    Fictions::Search.hidden_eighteen_matches?(@search_matched_ids, query)
  end

  def catalog_scope
    base = catalog_include_eighteen? ? Fiction.all : Fiction.not_eighteen
    current_content_filter.apply(base)
  end

  # 18+ tags count only when 18+ is on and the reader's own content filter does not cap the rating.
  def catalog_explicit_tags?
    catalog_include_eighteen? && !current_content_filter.hides_eighteen?
  end

  # Guests get 18+ only through the «Показувати 18+» switch. The notice explains why a title is missing.
  def guest_adult_hidden?
    !user_signed_in? && !catalog_include_eighteen?
  end

  def explicit_hidden_genre?
    genre_id = params[:genre].to_i
    genre_id.positive? && current_content_filter.hidden_genre_ids.include?(genre_id)
  end

  def list_locals
    {
      fictions: @fictions,
      pagy: @pagy,
      explicit_hidden_genre: @explicit_hidden_genre,
      hidden_eighteen_search: @hidden_eighteen_search,
      content_filter_notice: true
    }
  end

  def render_fictions_list
    render turbo_stream: turbo_stream_list_refresh(
      turbo_stream.update(
        'fiction-list-page',
        partial: 'fiction_lists/dynamic_content',
        locals: list_locals
      )
    )
  end
end
