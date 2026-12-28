# frozen_string_literal: true

# Stored TTS file and listener unlocks for one chapter.
# Soft delete hides the chapter; the audio row stays on the same chapter_id.
module ChapterAudiobook
  extend ActiveSupport::Concern

  included do
    has_one :chapter_audio, dependent: false
    has_many :audiobook_entitlements, dependent: false
    set_callback :real_destroy, :before, :purge_audiobook
  end

  def purge_audiobook
    Audiobooks::PurgeChapter.call(self)
  end
end
