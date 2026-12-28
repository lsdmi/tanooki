# frozen_string_literal: true

module Audiobooks
  # Who may fetch a ready chapter file: admin, active supporter/patron, or entitlement on this chapter.
  # 18+ stays closed until the reader gate is acknowledged.
  class ListenAccess
    TIERS = %w[supporter patron].freeze

    def self.status(...) = new(...).status

    def self.library?(user)
      user.present? && (user.admin? || TIERS.include?(user.buymeacoffee_tier))
    end

    def initialize(user:, chapter:, age_gate_passed:)
      @user = user
      @chapter = chapter
      @age_gate_passed = age_gate_passed
    end

    def status
      return :not_found unless Delivery.available?(@chapter)
      return :forbidden if gated?
      return :ok if listener?

      :forbidden
    end

    private

    def gated?
      @chapter.fiction.age_gated? && !@age_gate_passed
    end

    def listener?
      @user.admin? || subscriber? || entitled?
    end

    def subscriber?
      TIERS.include?(@user.buymeacoffee_tier)
    end

    def entitled?
      AudiobookEntitlement.exists?(user: @user, chapter: @chapter)
    end
  end
end
