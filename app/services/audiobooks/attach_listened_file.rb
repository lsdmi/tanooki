# frozen_string_literal: true

module Audiobooks
  # Admin upload after the owner has listened. Marks the chapter ready. Fiction requests stay pending until a snapshot.
  class AttachListenedFile
    Result = Data.define(:ok, :audio, :error)

    def self.call(...) = new(...).call

    def initialize(chapter:, file:, duration_seconds:, voice: ElevenLabsTts::VOICE_ID,
                   provider: ElevenLabsTts::PROVIDER)
      @chapter = chapter
      @file = file
      @duration_seconds = Integer(duration_seconds, exception: false)
      @voice = voice
      @provider = provider
    end

    def call
      refusal = refusal_reason
      return failure(refusal) if refusal

      mark_ready!(NarrationText.call(@chapter))
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.to_sentence)
    end

    private

    def refusal_reason
      return 'Потрібен MP3 після прослуховування.' if @file.blank?
      return NarrationText::EMPTY_REASON if NarrationText.call(@chapter).blank?

      nil
    end

    def mark_ready!(text)
      audio = ChapterAudio.find_or_create_by!(chapter: @chapter)
      audio.mark_ready!(
        file: @file, narration_text: text, voice: @voice, provider: @provider,
        duration_seconds: @duration_seconds
      )
      Result.new(ok: true, audio: audio.reload, error: nil)
    end

    def failure(message)
      Result.new(ok: false, audio: nil, error: message)
    end
  end
end
