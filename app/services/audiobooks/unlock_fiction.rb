# frozen_string_literal: true

module Audiobooks
  # Spends one Baka credit and opens every chapter of the fiction that already has ready audio.
  # Later chapters of the same fiction stay closed until another unlock or a subscription.
  class UnlockFiction
    Result = Data.define(:ok, :chapters, :error)

    def self.call(user:, fiction:)
      new(user:, fiction:).call
    end

    def initialize(user:, fiction:)
      @user = user
      @fiction = fiction
    end

    def call
      return failure('Твір недоступний.') if missing_fiction?

      @user.with_lock { unlock_under_lock }
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.to_sentence)
    end

    private

    def unlock_under_lock
      chapters = ready_chapters
      return failure('У цього твору ще немає озвучених розділів.') if chapters.empty?

      missing = missing_chapters(chapters)
      return success(chapters) if missing.empty?
      return failure('Немає кредитів Баки.') if @user.site_credits < 1

      created = grant!(missing)
      spend_or_rollback!(created, chapters)
    end

    def ready_chapters
      @fiction.chapters.released.includes(:chapter_audio, :fiction).select { |chapter| Delivery.available?(chapter) }
    end

    def missing_chapters(chapters)
      entitled_ids = AudiobookEntitlement.where(user: @user, chapter: chapters).pluck(:chapter_id)
      chapters.reject { |chapter| entitled_ids.include?(chapter.id) }
    end

    def grant!(chapters)
      chapters.map { |chapter| AudiobookEntitlement.create!(user: @user, chapter:) }
    end

    def spend_or_rollback!(created, chapters)
      spent = SiteCredits::Apply.call(
        user: @user, delta: -1, reason: 'spend_audiobook_fiction',
        reference: @fiction, already_locked: true
      )
      return success(chapters) if spent.ok

      created.each(&:destroy!)
      failure('Немає кредитів Баки.')
    end

    def missing_fiction?
      @fiction.blank? || @fiction.deleted? || @fiction.merged_into_id.present?
    end

    def success(chapters)
      Result.new(ok: true, chapters:, error: nil)
    end

    def failure(message)
      Result.new(ok: false, chapters: [], error: message)
    end
  end
end
