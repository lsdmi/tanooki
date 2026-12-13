# frozen_string_literal: true

module Fictions
  module Covers
    # Adds one extra cover to a fiction. The upload is converted to WebP when needed, checked like the primary
    # cover, and placed after the last existing extra cover.
    class Create
      Result = Data.define(:ok, :cover, :error)

      def self.call(...) = new(...).call

      def initialize(fiction:, image:, volume_number: nil, caption: nil)
        @fiction = fiction
        @image = image
        @volume_number = volume_number
        @caption = caption
      end

      def call
        # Size is checked on the upload itself: a big JPEG must not pass just because its WebP copy is small.
        size_errors = CoverImageValidator.size_errors(image)
        return failure(size_errors) if size_errors.any?

        normalized = Fictions::CoverUploadNormalizer.call(image)
        validator = CoverImageValidator.new(normalized)
        return failure(validator.errors) unless validator.valid?

        persist(normalized)
      rescue Fictions::CoverUploadNormalizer::Error => e
        failure([e.message])
      end

      private

      attr_reader :fiction, :image, :volume_number, :caption

      def persist(normalized)
        cover = fiction.covers.new(volume_number:, caption:, position: next_position)
        cover.image.attach(normalized) if normalized.present?
        cover.save!
        Result.new(ok: true, cover:, error: nil)
      rescue ActiveRecord::RecordInvalid => e
        failure(e.record.errors.full_messages)
      rescue ActiveRecord::RecordNotUnique
        failure(['Обкладинка для цього тому вже є.'])
      end

      def next_position
        (fiction.covers.maximum(:position) || -1) + 1
      end

      def failure(messages)
        Result.new(ok: false, cover: nil, error: messages)
      end
    end
  end
end
