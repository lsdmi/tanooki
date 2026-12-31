# frozen_string_literal: true

module AiTranslationMarkers
  # Team members write their own pair. Admins may write any pair. Other teams are refused.
  class Declare
    Result = Data.define(:pair, :error) do
      def success?
        error.nil?
      end
    end

    def self.call(user:, fiction:, scanlator:, ai_assist:)
      new(user:, fiction:, scanlator:, ai_assist:).call
    end

    def initialize(user:, fiction:, scanlator:, ai_assist:)
      @user = user
      @fiction = fiction
      @scanlator = scanlator
      @ai_assist = ai_assist.to_s
    end

    def call
      error = refusal
      return Result.new(pair: nil, error:) if error

      pair.ai_assist = ai_assist
      return Result.new(pair:, error: pair.errors.full_messages.to_sentence) unless pair.save

      Result.new(pair:, error: nil)
    end

    private

    attr_reader :user, :fiction, :scanlator, :ai_assist

    def refusal
      return I18n.t('ai_translation_markers.errors.forbidden') unless allowed?
      return I18n.t('ai_translation_markers.errors.missing_pair') unless pair
      unless FictionScanlator::AI_ASSIST_VALUES.include?(ai_assist)
        return I18n.t('ai_translation_markers.errors.invalid')
      end
      return I18n.t('ai_translation_markers.errors.original') if original_assisted?

      nil
    end

    def allowed?
      user.admin? || user.scanlators.exists?(id: scanlator.id)
    end

    def pair
      return @pair if defined?(@pair)

      @pair = FictionScanlator.find_by(fiction:, scanlator:)
    end

    def original_assisted?
      ai_assist == 'assisted' && Pair.original?(fiction)
    end
  end
end
