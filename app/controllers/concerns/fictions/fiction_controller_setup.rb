# frozen_string_literal: true

module Fictions
  # Shared before_action callbacks and private helpers for {FictionsController}.
  module FictionControllerSetup
    extend ActiveSupport::Concern

    private

    def set_fiction
      @fiction = @commentable = find_live_fiction
    rescue ActiveRecord::RecordNotFound
      redirect_merged_fiction || raise
    end

    def find_live_fiction
      scope = if action_name.to_sym.in?(self.class::CHAPTER_LIST_ACTIONS)
                Fiction
              elsif action_name == 'show'
                Fiction.includes(:genres, :scanlators, :fiction_ratings, cover_attachment: :blob,
                                                                         covers: { image_attachment: :blob })
              else
                Fiction.includes(:genres, :scanlators, cover_attachment: :blob)
              end
      scope.find(params.expect(:id))
    end

    def redirect_merged_fiction
      target = MergedRedirect.new(params[:id]).target
      return if target.nil?

      redirect_to merged_fiction_location(target), status: :moved_permanently
    end

    def merged_fiction_location(target)
      route = request.path_parameters.merge(id: target.slug)
      url_for(route.merge(request.query_parameters).merge(only_path: true))
    end

    def track_fiction_visit
      track_visit(@fiction)
    end

    def adsense_allowed?
      return false if fiction_ads_fully_excluded?

      super
    end

    def fiction_ads_fully_excluded?
      return false unless @fiction

      @fiction.licensed? || @fiction.slug.in?(self.class::AD_EXCLUDED_SLUGS)
    end

    def set_genres
      @genres = Genre.order(:name)
    end

    def authorize_fiction
      policy = Fictions::Authorization.new(current_user, @fiction)
      return redirect_to root_path unless policy.edit?

      guard_licensed_fiction if @fiction.license_frozen_for?(current_user)
    end

    # Edit still opens (license block only); update only carries an unmark within the grace period.
    def guard_licensed_fiction
      return if action_name == 'edit'
      return if action_name == 'update' && @fiction.license_clearable_by?(current_user)

      if action_name == 'destroy'
        render turbo_stream: turbo_stream_alert(t('fictions.license.frozen'))
      else
        redirect_to fiction_path(@fiction), alert: t('fictions.license.frozen')
      end
    end

    def authorize_fiction_creation
      return if can_create_fiction?

      redirect_to new_scanlator_path
    rescue ActiveRecord::RecordNotFound
      raise unless Contests::PublicAccess.visible?(current_user)

      redirect_to rules_path(anchor: 'contest-rules'), alert: t('contests.submit.missing')
    end

    def can_create_fiction?
      policy = Fictions::Authorization.new(current_user, nil)
      return policy.create? unless contest_mode?

      policy.create?(contest: contest_for_creation!)
    end

    def contest_for_creation!
      raise ActiveRecord::RecordNotFound unless Contests::PublicAccess.visible?(current_user)

      contest = Contest.friendly.find(contest_param)
      raise ActiveRecord::RecordNotFound if contest.draft?

      contest
    end

    def render_fiction_show_fragment
      @show_presenter = FictionShowPresenter.new(
        @fiction, current_user, params, content_filter: current_content_filter
      )
      render layout: false
    end
  end
end
