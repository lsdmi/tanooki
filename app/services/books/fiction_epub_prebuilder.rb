# frozen_string_literal: true

module Books
  # Nightly pass (Books::PrebuildFictionEpubsJob): builds the whole-fiction EPUB of the most-read finished fictions
  # that have no current file, so readers get a ready file instead of waiting for a build.
  #
  # The builds go to the heavy queue spaced SPACING apart, so the worker memory settles between them and a reader's
  # section build never waits behind a burst. A night is capped at MAX_BUILDS, and skipped when the worker is
  # already running high (Workers::MemoryGuard restarts it at 750 MB).
  class FictionEpubPrebuilder
    MAX_BUILDS = 10
    SPACING = 5.minutes
    MAX_START_RSS_MB = 600

    # skipped: nil when the pass ran, otherwise :disabled or :memory.
    Result = Data.define(:built, :skipped)

    def self.call(**)
      new(**).call
    end

    def initialize(max_builds: MAX_BUILDS, memory: Workers::MemoryGuard)
      @max_builds = max_builds
      @memory = memory
    end

    def call
      return Result.new(built: [], skipped: :disabled) if FictionEpubEligibility.disabled?
      return Result.new(built: [], skipped: :memory) if busy?

      Result.new(built: build_missing, skipped: nil)
    end

    private

    def busy?
      rss = @memory.rss_mb
      rss.present? && rss >= MAX_START_RSS_MB
    end

    def build_missing
      built = []
      candidates.each do |fiction|
        break if built.size >= @max_builds

        built << fiction.id if build(fiction, built.size)
      end
      built
    end

    # Same definition of finished as FictionEpubEligibility, most read first.
    def candidates
      Fiction.not_licensed.where.not(completed_at: nil).order(views: :desc, id: :asc)
    end

    def build(fiction, position)
      Library::RequestMemo.reset
      eligibility = FictionEpubEligibility.new(fiction)
      return false unless eligibility.eligible?

      export, created = EpubExportRequest.find_or_create_shared_for!(eligibility, enforce_limit: false)
      export.enqueue_generation!(wait: position * SPACING) if created
      created
    end
  end
end
