# frozen_string_literal: true

module Audiobooks
  # After a batch upload, pending requesters of that fiction get every chapter ready at that moment.
  class FulfillFictionRequests
    Result = Data.define(:ok, :count, :error)

    def self.call(fiction:)
      new(fiction:).call
    end

    def initialize(fiction:)
      @fiction = fiction
    end

    def call
      return failure('Ще немає готових розділів цього твору.') if ready_chapters.empty?

      count = 0
      AudiobookRequest.pending.where(fiction: @fiction).find_each do |request|
        GrantReadyChapters.call(user: request.user, fiction: @fiction)
        request.update!(status: :fulfilled)
        count += 1
      end
      Result.new(ok: true, count:, error: nil)
    end

    private

    def ready_chapters
      @fiction.chapters.released.includes(:chapter_audio, :fiction).select { |chapter| Delivery.available?(chapter) }
    end

    def failure(message)
      Result.new(ok: false, count: 0, error: message)
    end
  end
end
