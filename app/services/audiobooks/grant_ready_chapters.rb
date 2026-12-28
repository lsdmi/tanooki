# frozen_string_literal: true

module Audiobooks
  # Opens every currently ready chapter of one fiction for one listener.
  class GrantReadyChapters
    def self.call(user:, fiction:)
      new(user:, fiction:).call
    end

    def initialize(user:, fiction:)
      @user = user
      @fiction = fiction
    end

    def call
      ready_chapters.each do |chapter|
        AudiobookEntitlement.find_or_create_by!(user: @user, chapter:)
      end
    end

    private

    def ready_chapters
      @fiction.chapters.released.includes(:chapter_audio, :fiction).select { |chapter| Delivery.available?(chapter) }
    end
  end
end
