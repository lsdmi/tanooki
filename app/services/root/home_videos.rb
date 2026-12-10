# frozen_string_literal: true

module Root
  # Home «Блоги та відео»: latest videos so they interleave naturally with recent blogs.
  class HomeVideos
    CACHE_KEY = 'home_videos/v3'
    CACHE_TTL = 12.hours

    def self.call
      new.call
    end

    def call
      ids = Rails.cache.fetch(CACHE_KEY, expires_in: CACHE_TTL) { select_ids }
      load_videos(ids)
    end

    private

    def limit
      VideosHelper::HOME_VIDEO_LIMIT
    end

    def base_scope
      YoutubeVideo.one_per_video
    end

    def select_ids
      base_scope.order(published_at: :desc, id: :desc).limit(limit).pluck(:id)
    end

    def load_videos(ids)
      videos = YoutubeVideo.where(id: ids).order(published_at: :desc, id: :desc).to_a
      return videos if videos.size >= limit

      needed = limit - videos.size
      filler = base_scope.where.not(id: videos.map(&:id)).order(published_at: :desc, id: :desc).limit(needed).to_a
      videos + filler
    end
  end
end
