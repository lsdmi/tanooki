# frozen_string_literal: true

# A whole-fiction EPUB is one shared file per (fiction, fingerprint), not one per reader: about half of the
# builds on production repeat the same content. A shared request has a fiction_id and no user.
module EpubExportRequestShared
  extend ActiveSupport::Concern

  # The file only changes when the fingerprint does, so it can outlive the 24 hours of a personal export.
  SHARED_TTL = 30.days
  # Whole-fiction builds are the heaviest the worker takes. Past this many in flight, readers wait.
  MAX_IN_FLIGHT_SHARED = 3
  # A queued build whose job is long gone must not be joined forever.
  STALE_QUEUED_SHARED_AFTER = 2.hours
  # An older file stays this long after a newer one is ready, so a download already under way still finishes.
  SUPERSEDED_GRACE = 1.day

  included do
    belongs_to :fiction, optional: true

    scope :shared, -> { where.not(fiction_id: nil) }
    # Shared files whose fingerprint is no longer current (a newer ready file exists for the fiction) or whose
    # build failed. Expired ones are the purge's own business.
    scope :superseded_shared, lambda {
      shared.where(created_at: ..SUPERSEDED_GRACE.ago, status: %i[ready failed])
            .where(<<~SQL.squish, statuses[:ready])
              status = #{statuses[:failed]} OR EXISTS (
                SELECT 1 FROM epub_export_requests newer
                WHERE newer.fiction_id = epub_export_requests.fiction_id AND newer.status = ?
                  AND newer.id > epub_export_requests.id)
            SQL
    }

    validates :user, presence: true, unless: :shared?
  end

  class_methods do
    # Changes when a chapter is added, removed or edited (Action Text touches its chapter) or the title changes.
    def shared_fingerprint(fiction:, rich_text_ids:, chapters:)
      ids = Array(rich_text_ids).map(&:to_i).sort.uniq.join(',')
      updated_at = chapters.map(&:updated_at).max.to_i
      Digest::SHA256.hexdigest("fiction:#{fiction.id}|#{ids}|#{fiction.title}|#{updated_at}")
    end

    def find_shared_for(fiction:, fingerprint:)
      export = shared.active
                     .where(fiction_id: fiction.id, content_fingerprint: fingerprint,
                            status: %i[queued processing ready])
                     .where('status <> ? OR created_at > ?', statuses[:queued], STALE_QUEUED_SHARED_AFTER.ago)
                     .order(created_at: :desc)
                     .first
      export && refreshed_for_reuse(export)
    end

    # When the file a reader would get right now was built, or nil when the next click has to build it. Read-only:
    # unlike find_shared_for it never touches a request, so a page render can call it.
    def ready_shared_built_at(eligibility)
      export = shared.ready.active
                     .where(fiction_id: eligibility.fiction.id, content_fingerprint: eligibility.fingerprint)
                     .order(created_at: :desc).first
      export.built_at if export&.downloadable?
    end

    def shared_in_flight_limit_reached?
      shared.where(status: %i[queued processing], created_at: self::STALE_PROCESSING_AFTER.ago..)
            .count >= MAX_IN_FLIGHT_SHARED
    end
  end

  class_methods do
    # Returns [request, created]. An existing or running build is joined instead of duplicated; [nil, false] means
    # the worker is saturated (readers only: the nightly prebuild spaces its own builds out). The fiction row lock
    # keeps two readers from creating the same build.
    def find_or_create_shared_for!(eligibility, enforce_limit: true)
      fiction = eligibility.fiction
      fingerprint = eligibility.fingerprint

      transaction do
        Fiction.lock.where(id: fiction.id).pick(:id)
        existing = find_shared_for(fiction:, fingerprint:)
        next [existing, false] if existing
        next [nil, false] if enforce_limit && shared_in_flight_limit_reached?

        [create_shared!(eligibility, fingerprint), true]
      end
    end

    private

    def create_shared!(eligibility, fingerprint)
      create!(fiction: eligibility.fiction, rich_text_ids: eligibility.rich_text_ids,
              content_fingerprint: fingerprint, expires_at: SHARED_TTL.from_now)
    end
  end

  def shared?
    fiction_id.present?
  end

  # A request with no job behind it would be joined by every reader until it expires, so a failed enqueue marks it
  # failed right away.
  def enqueue_generation!(wait: nil)
    job = wait ? Books::GenerateEpubJob.set(wait:) : Books::GenerateEpubJob
    job.perform_later(id)
  rescue StandardError => e
    update!(status: :failed, error_message: Books::GenerateEpubJob.export_error_message(e))
    raise
  end
end
