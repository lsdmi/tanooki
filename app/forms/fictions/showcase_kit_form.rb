# frozen_string_literal: true

module Fictions
  # Admin form for the current showcase season: name, five slugs, banner, and lettering.
  class ShowcaseKitForm
    include ActiveModel::Model

    Slot = Struct.new(:position, :slug, :banner, :lettering, :fiction, keyword_init: true)

    attr_accessor :name, :slots
    attr_reader :season

    def initialize(season: ShowcaseSeason.current_season, name: nil, slots: nil)
      @season = season
      @name = name.presence || season&.name || 'Q1 2027'
      @slots = slots || self.class.slots_from(season)
    end

    def self.slots_from(season)
      entries = season ? loaded_entries(season) : []
      by_position = entries.index_by(&:position)

      (1..ShowcaseSeason::SLOT_COUNT).map do |position|
        entry = by_position[position]
        Slot.new(position:, slug: entry&.fiction&.slug.to_s, fiction: entry&.fiction)
      end
    end

    def self.loaded_entries(season)
      season.entries.includes(fiction: [{ banner_attachment: :blob }, { lettering_attachment: :blob }])
    end
    private_class_method :loaded_entries

    def save
      return unless slots_resolved? && uploads_valid?

      persist!
      IndexShowcase.bust_cache!
      season
    end

    private

    def slots_resolved?
      errors.add(:base, 'Вкажіть сезон.') if name.to_s.strip.blank?
      seen = {}
      slots.each { |slot| resolve_slot(slot, seen) }
      errors.empty?
    end

    def resolve_slot(slot, seen)
      slot.slug = slot.slug.to_s.strip
      return if slot.slug.blank?

      fiction = Fiction.find_by(slug: slot.slug)
      return assign_fiction(slot, fiction, seen) if fiction && !seen.key?(fiction.id)

      errors.add(:base, slot_error(slot, fiction))
    end

    def assign_fiction(slot, fiction, seen)
      seen[fiction.id] = true
      slot.fiction = fiction
    end

    def slot_error(slot, fiction)
      return "Немає твору зі slug «#{slot.slug}»." if fiction.nil?

      "Slug «#{slot.slug}» повторюється."
    end

    def uploads_valid?
      slots.each do |slot|
        next if slot.fiction.nil?

        validate_upload(slot, :banner, BannerImageValidator)
        validate_upload(slot, :lettering, LetteringImageValidator)
      end
      errors.empty?
    end

    def validate_upload(slot, attribute, validator_class)
      file = slot.public_send(attribute)
      return if file.blank?

      validator = validator_class.new(file)
      return if validator.valid?

      validator.errors.each { |message| errors.add(:base, "#{slot.slug}: #{message}") }
    end

    def persist!
      ShowcaseSeason.transaction do
        season = current_or_new_season
        replace_entries(season)
        attach_uploads
        @season = season
      end
    end

    def current_or_new_season
      season = ShowcaseSeason.current_season || ShowcaseSeason.new(current: true)
      season.update!(name: name.to_s.strip, current: true)
      ShowcaseSeason.where.not(id: season.id).find_each { |row| row.update!(current: false) }
      season
    end

    def replace_entries(season)
      season.entries.destroy_all
      slots.each do |slot|
        next if slot.fiction.nil?

        season.entries.create!(fiction: slot.fiction, position: slot.position)
      end
    end

    def attach_uploads
      slots.each do |slot|
        next if slot.fiction.nil?

        slot.fiction.banner.attach(slot.banner) if slot.banner.present?
        slot.fiction.lettering.attach(slot.lettering) if slot.lettering.present?
      end
    end
  end
end
