# frozen_string_literal: true

require 'test_helper'

class ChapterAudioTest < ActiveSupport::TestCase
  setup do
    @chapter = chapters(:one)
  end

  test 'one chapter keeps a single audio row' do
    ChapterAudio.create!(chapter: @chapter)
    duplicate = ChapterAudio.new(chapter: @chapter)

    assert_not duplicate.valid?
    assert_predicate duplicate.errors[:chapter_id], :present?
  end

  test 'mark_ready stores a fixture mp3 on the default storage service' do
    audio = ready_audio

    assert_predicate audio, :ready?
    assert_predicate audio.file, :attached?
    assert_equal 'test', audio.file.blob.service_name
  end

  test 'mark_ready does not use the public chapter image service' do
    audio = ready_audio

    assert_not_equal Rails.configuration.x.chapter_images.service.to_s, audio.file.blob.service_name
  end

  test 'mark_ready stores the digest of the narrated text' do
    text = "Розділ перший.\n\nТекст для озвучки."
    audio = ready_audio(text:)

    assert_equal Audiobooks::ContentDigest.call(text), audio.content_digest
    assert_equal text.length, audio.char_count
  end

  test 'editing chapter text leaves ready audio in place' do
    audio = ready_audio
    digest = audio.content_digest

    @chapter.content = "<p>#{'У тексті змінили два слова. ' * 40}</p>"
    @chapter.save!
    audio.reload

    assert_predicate audio, :ready?
    assert_predicate audio.file, :attached?
    assert_equal digest, audio.content_digest
  end

  test 'ready is rejected without a file' do
    audio = ChapterAudio.create!(chapter: @chapter)

    assert_raises(ActiveRecord::RecordInvalid) do
      audio.update!(status: :ready, content_digest: Audiobooks::ContentDigest.call('текст'))
    end
  end

  private

  def ready_audio(text: 'Старий текст розділу для озвучки.')
    audio = ChapterAudio.create!(chapter: @chapter)
    audio.mark_ready!(
      file: mp3_upload,
      narration_text: text,
      voice: 'ndzBDh5VK0dFeOP73Guh',
      provider: 'elevenlabs',
      duration_seconds: 8
    )
    audio.reload
  end

  def mp3_upload
    {
      io: file_fixture('chapter_audio.mp3').open,
      filename: 'chapter_audio.mp3',
      content_type: 'audio/mpeg'
    }
  end
end
