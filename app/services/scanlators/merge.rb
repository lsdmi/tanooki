# frozen_string_literal: true

module Scanlators
  # Moves chapters, fictions, members, and contest rows onto the surviving team, then soft-deletes the source.
  # One transaction. DRY_RUN=1 prints the same report and rolls the write back.
  class Merge
    class Conflict < StandardError; end

    FILLABLE = %i[description notice telegram_id bank_url extra_url].freeze

    def self.call(source:, target:, admin:)
      new(source:, target:, admin:).call
    end

    def initialize(source:, target:, admin:)
      @source = source
      @target = target
      @admin = admin
      @report = Report.new
    end

    def call
      check_arguments!
      return finish_existing if already_merged?

      Scanlator.transaction { write_all }
      publish! unless dry_run?
      report.to_s
    rescue Conflict => e
      report.conflict(e.message)
      raise
    end

    private

    attr_reader :source, :target, :admin, :report

    def check_arguments!
      raise ArgumentError, 'admin required' unless admin&.admin?
      raise ArgumentError, 'source and target must differ' if source.id == target.id
      raise ArgumentError, 'target is not live' if target.deleted?
      raise ArgumentError, 'source was merged elsewhere' if merged_elsewhere?
    end

    def already_merged?
      source.deleted? && source.merged_into_id == target.id
    end

    def merged_elsewhere?
      source.merged_into_id.present? && source.merged_into_id != target.id
    end

    def dry_run?
      ActiveModel::Type::Boolean.new.cast(ENV.fetch('DRY_RUN', nil))
    end

    def finish_existing
      publish! unless dry_run?
      report.already_merged
    end

    def write_all
      Rows.new(source:, target:, report:).call
      fill_blank_fields
      copy_missing_art
      retire_source
      raise ActiveRecord::Rollback if dry_run?
    end

    def fill_blank_fields
      filled = FILLABLE.select { |field| blank_on_target?(field) }
      filled.each { |field| target[field] = source[field] }
      target.save!(validate: false) if filled.any?
      report.fields(filled)
    end

    def blank_on_target?(field)
      target[field].blank? && source[field].present?
    end

    def retire_source
      source.merged_into = target
      source.save!(validate: false)
      source.reload.destroy!
    end

    def publish!
      team = target.reload
      stamp_telegram if team.telegram_id.present?
      claim_clean_slug(team)
      expire_team_caches
    end

    def claim_clean_slug(team)
      ClaimCleanSlug.new(team, held_by: Scanlator.with_deleted.find(source.id)).call
    end

    def expire_team_caches
      Scanlators::StatsCacheInvalidation.for_scanlator_ids([source.id, target.id])
      Search::OverlayDirectory.clear!
    end

    def copy_missing_art
      preload_art
      copy_attachment(:avatar)
      copy_attachment(:banner)
    end

    def preload_art
      ActiveRecord::Associations::Preloader.new(
        records: [source, target],
        associations: %i[avatar_attachment banner_attachment]
      ).call
    end

    def copy_attachment(name)
      blob = source.public_send(name).blob
      return if blob.blank? || target.public_send(name).attached?

      # Share the blob without re-saving the team: merge already skipped profile validations.
      ActiveStorage::Attachment.create!(name: name.to_s, record: target, blob:)
    end

    def stamp_telegram
      Scanlators::StampExistingReleases.call(target)
      Scanlators::TelegramReady.call(target)
    end
  end
end
