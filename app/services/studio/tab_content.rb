# frozen_string_literal: true

module Studio
  # Loads instance variables for the active Studio tab (blogs, pokemons, teams, etc.).
  class TabContent
    include Pagy::Backend
    include ParagraphReportsLoader
    include CommentsLoader
    include InboxLoader

    ASSIGNMENT_KEYS = %i[
      pagy publications pokemon_show scanlators fictions avatars bookshelves epub_export_requests
      api_tokens
      site_credits
      site_credit_ledger_entries
      cover_quality_flags
      listing_nudge_flags
      fiction_open_report_counts
      inbox_filter inbox_counts inbox_entries inbox_review_comment_ids inbox_review_ratings
      inbox_last_read_comment_id inbox_last_read_report_id works_filter posts_filter teams_filter
      paragraph_report_digests
    ].freeze

    def initialize(user, active_tab, params = {})
      @user = user
      @active_tab = TabCatalog.normalize_tab_id(active_tab)
      @params = params
    end

    def call
      send("#{@active_tab}_content_loader")
    end

    def to_controller_assignments
      ASSIGNMENT_KEYS.index_with { |key| instance_variable_get(:"@#{key}") }
    end

    private

    attr_reader :user, :active_tab, :params

    def blogs_content_loader
      # List uses publications.excerpt only — do not with_rich_text_description here.
      @posts_filter = PostsFilter.new(user.publications, params)
      @pagy, @publications = pagy(@posts_filter.call, limit: 12)
    end

    def pokemons_content_loader
      @pokemon_show = Pokemons::StudioTab.new(user, claim_visit: true, defer_arena: true)
    end

    def teams_content_loader
      @teams_filter = TeamsFilter.new(scanlators_scope, params)
      @pagy, @scanlators = pagy(
        @teams_filter.call,
        limit: 30,
        page: params[:page]
      )
    end

    def access_content_loader
      @api_tokens = user.api_tokens.active.order(created_at: :desc)
    end

    def shop_content_loader
      @site_credits = user.reload.site_credits
      @site_credit_ledger_entries = user.site_credit_ledger_entries.order(created_at: :desc).limit(3)
    end

    # The settings page reads its state from the content filter and notification helpers in its partials.
    def settings_content_loader; end

    def scanlators_scope
      if user.admin?
        Scanlator.includes(avatar_attachment: :blob).order(:title)
      else
        user.scanlators.includes(avatar_attachment: :blob).order(:title)
      end
    end

    def writings_content_loader
      @works_filter = WorksFilter.new(fiction_base_scope, params)
      @pagy, @fictions = pagy(@works_filter.call.includes(:genres, cover_attachment: :blob), limit: 12)
      @cover_quality_flags = Fictions::CoverQualityFlags.for_fictions(@fictions)
      @listing_nudge_flags = Catalog::ListingNudgeFlags.for_fictions(@fictions)
      @fiction_open_report_counts = open_report_counts_by_fiction(@fictions)
    end

    def profile_content_loader
      @avatars = fetch_avatars
    end

    def bookshelves_content_loader
      scope = user.admin? ? Bookshelf.ordered : user.bookshelves.ordered
      @pagy, @bookshelves = pagy(scope, limit: 20)
    end

    def epub_exports_content_loader
      EpubExportRequest.sync_processing_for(user)
      scope = user.admin? ? EpubExportRequest.all : user.epub_export_requests
      @pagy, @epub_export_requests = pagy(
        scope.includes(:file_attachment, :fiction).order(created_at: :desc),
        limit: 10
      )
    end

    def fiction_base_scope
      user.admin? ? Fiction.all : Fiction.where(id: user.fictions.select(:id))
    end

    def fetch_avatars
      Rails.cache.fetch('avatars', expires_in: 1.day) do
        Avatar.includes(:image_attachment).order(created_at: :desc)
      end
    end

    def fiction_all
      Fiction.finished_last.order(:title)
    end

    def dashboard_fiction_list
      Fiction.where(id: user.fictions.select(:id)).finished_last.order(:title)
    end
  end
end
