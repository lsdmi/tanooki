# frozen_string_literal: true

module Audiobooks
  # Turns one inbox .txt into an unlistened MP3 in outbox. Does not mark site audio ready.
  class GenerateInbox
    class Error < StandardError; end

    def self.call(inbox_path, force: false, tts: ElevenLabsTts)
      new(inbox_path, force:, tts:).call
    end

    def self.default_outbox
      Rails.root.join('tmp/audiobooks/outbox')
    end

    def initialize(inbox_path, force:, tts:)
      @inbox_path = Pathname(inbox_path)
      @force = force
      @tts = tts
    end

    def call
      text = inbox_text
      outbox = destination
      outbox.dirname.mkpath
      outbox.binwrite(synthesize(text))
      outbox
    end

    private

    def inbox_text
      text = @inbox_path.read.to_s.strip
      raise Error, 'inbox text is blank' if text.blank?

      text
    end

    def destination
      outbox = self.class.default_outbox.join(@inbox_path.sub_ext('.mp3').basename)
      raise Error, "outbox already has #{outbox.basename}; pass force to regenerate" if outbox.exist? && !@force

      outbox
    end

    def synthesize(text)
      join_chunks(split_text(text))
    rescue ElevenLabsTts::Error => e
      raise unless length_rejected?(e) && text.length > 1_000

      join_chunks(split_in_half(text))
    end

    def join_chunks(chunks)
      chunks.each_with_index.map { |chunk, index| @tts.call(chunk, **neighbors(chunks, index)) }.join
    end

    def neighbors(chunks, index)
      {
        previous_text: (chunks[index - 1].last(500) if index.positive?),
        next_text: (chunks[index + 1].first(500) if index < chunks.size - 1)
      }
    end

    def split_text(text)
      return [text] if text.length <= ElevenLabsTts::MAX_CHARS

      text.split("\n\n").each_with_object(['']) { |paragraph, chunks| append_paragraph(chunks, paragraph) }
    end

    def append_paragraph(chunks, paragraph)
      candidate = chunks.last.empty? ? paragraph : "#{chunks.last}\n\n#{paragraph}"
      if candidate.length > ElevenLabsTts::MAX_CHARS && chunks.last.present?
        chunks << paragraph
      else
        chunks[-1] = candidate
      end
    end

    def split_in_half(text)
      split_at = text.rindex("\n\n", text.length / 2) || (text.length / 2)
      [text[0...split_at].strip, text[split_at..].strip]
    end

    def length_rejected?(error)
      error.message.match?(/limit|too long|max.*char|characters/i)
    end
  end
end
