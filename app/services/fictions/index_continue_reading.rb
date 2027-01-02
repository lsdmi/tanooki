# frozen_string_literal: true

module Fictions
  # Recent in-progress readings for the signed-in catalog continue rail.
  class IndexContinueReading
    LIMIT = 12
    MIN_COUNT = 8

    def self.call(user:, filter: ContentFilters::Preference.open)
      new(user:, filter:).call
    end

    def initialize(user:, filter:)
      @user = user
      @filter = filter
    end

    def call
      return [] if @user.blank?

      readings = recent_readings.select { |reading| reading.chapter.present? }
      readings.size < MIN_COUNT ? [] : readings
    end

    private

    def recent_readings
      @user.readings.active.recent
           .where(fiction_id: visible_fiction_ids)
           .includes(:chapter, fiction: { cover_attachment: :blob })
           .limit(LIMIT)
    end

    def visible_fiction_ids
      @filter.with(hide_ai_translations: false)
             .apply(Fiction.where(id: @user.readings.select(:fiction_id))).select(:id)
    end
  end
end
