# frozen_string_literal: true

# Landing page with featured fictions, tales, videos, and promotional content.
class HomeController < ApplicationController
  before_action :pokemon_appearance, only: [:index]

  def index
    @hero_banner = Root::HeroBanner.current(preview_key: params[:banner])
    @site_announcement = current_site_announcement
    @top_fictions = top_fictions
    assign_recently_updated
    @videos = videos
    @video_tag_counts = search_tag_counts(
      Search::TagCounts.labels_from_youtube_videos(@videos, limit: Search::TagCounts::HOME_YOUTUBE_TAG_LIMIT)
    )
    @top_tale = top_tale
    @tales = tales
  end

  private

  def current_site_announcement
    SiteAnnouncements::Current.call(
      user: current_user,
      dismissed_ids: SiteAnnouncements::GuestCookie.read(cookies)
    )
  end

  def tales
    scope = Publication.published
                       .includes(cover_attachment: :blob)
                       .recent
    scope = scope.where.not(id: @top_tale.id) if @top_tale
    scope.limit(Root::TalesHelper::MIXED_FEED_LIMIT)
  end

  def top_fictions
    shown = Fictions::IndexVariablesManager.hot_updates(filter: current_content_filter)
                                           .includes(:fiction_ratings)
                                           .limit(10)
                                           .to_a
    @top_fictions_hidden = hidden_among(Fictions::IndexHotUpdates.head_ids(10), shown)
    shown
  end

  def assign_recently_updated
    shown = Fictions::IndexVariablesManager.latest_updates_for_homepage(filter: current_content_filter).to_a
    @recently_updated_fictions = shown
    @recently_updated_hidden = hidden_among(
      Fictions::IndexVariablesManager.pool_head(:latest_updates, Fictions::IndexVariablesManager::LATEST_UPDATES_HOME_LIMIT),
      shown
    )
    return if shown.blank?

    @recently_updated_chapters = Fictions::LatestReleasedChapters.for_fiction_ids(shown.map(&:id))
  end

  def hidden_among(pool_ids, shown)
    current_content_filter.dropped_from(pool_ids, shown.map(&:id))
  end

  def top_tale
    publication_id = Rails.cache.fetch(Publications::PublicCache::TOP_TALE_KEY, expires_in: 12.hours) do
      Publication.published.highlights.recent.limit(1).pick(:id)
    end
    return if publication_id.blank?

    published_catalog.highlights.find_by(id: publication_id)
  end

  def published_catalog
    Publication.published.includes(cover_attachment: :blob)
  end

  def videos
    Root::HomeVideos.call
  end
end
