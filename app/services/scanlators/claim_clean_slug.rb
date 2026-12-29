# frozen_string_literal: true

module Scanlators
  # When a team's slug still has the UUID friendly_id appended and the clean slug is free,
  # take the clean slug and leave the UUID slug as a merged redirect.
  # If the clean slug is held only by `held_by` (the source of this merge), free it first.
  class ClaimCleanSlug
    UUID_SUFFIX = /-([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})\z/

    def initialize(scanlator, held_by: nil)
      @scanlator = scanlator
      @held_by = held_by
    end

    def call
      clean = available_clean_slug
      return scanlator unless clean

      take_clean_slug(clean)
    rescue ActiveRecord::RecordNotUnique
      scanlator.reload
    end

    private

    def take_clean_slug(clean)
      old_slug = scanlator.slug
      Scanlator.transaction do
        free_held_slug(clean)
        scanlator.slug = clean
        scanlator.save!(validate: false)
        remember_old_slug(old_slug)
      end
      scanlator
    end

    attr_reader :scanlator, :held_by

    def available_clean_slug
      return if scanlator.deleted?

      match = scanlator.slug.to_s.match(UUID_SUFFIX)
      return unless match

      clean = scanlator.slug.sub(UUID_SUFFIX, '')
      return if clean.blank?
      return clean if slug_free?(clean)
      return clean if held_by_source?(clean)

      nil
    end

    def slug_free?(clean)
      !Scanlator.with_deleted.exists?(slug: clean)
    end

    def held_by_source?(clean)
      held_by.present? && held_by.slug == clean
    end

    def free_held_slug(clean)
      return unless held_by_source?(clean)

      # The retired source must free the unique slug; validations on a deleted row would block the rename.
      held_by.slug = "#{clean}-merged-#{held_by.id}"
      held_by.save!(validate: false)
    end

    def remember_old_slug(old_slug)
      redirect = scanlator.dup
      redirect.slug = old_slug
      redirect.merged_into = scanlator
      redirect.deleted_at = Time.current
      # The tombstone is only a 301. Keep it off Telegram so create callbacks cannot stamp a second channel.
      redirect.telegram_id = nil
      redirect.telegram_ready_at = nil
      redirect.save!(validate: false)
    end
  end
end
