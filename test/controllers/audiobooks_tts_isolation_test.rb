# frozen_string_literal: true

require 'test_helper'

class AudiobooksTtsIsolationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:user_one)
    @member = users(:user_two)
    @member.update!(site_credits: 1, buymeacoffee_tier: 'supporter')
    @chapter = chapters(:one)
    @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    @chapter.save!
    Audiobooks::AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
  end

  test 'site audio requests do not call tts' do
    Audiobooks::ElevenLabsTts.stub(:call, ->(*) { flunk('TTS called') }) do
      get audio_url
      sign_in @member
      get audio_url
      get audio_chapter_url(@chapter)
      post audio_unlocks_url, params: { fiction_id: @chapter.fiction_id }
      sign_in @admin
      get admin_audiobooks_url
    end

    assert_response :success
  end

  private

  def mp3_upload
    {
      io: file_fixture('chapter_audio.mp3').open,
      filename: 'chapter_audio.mp3',
      content_type: 'audio/mpeg'
    }
  end
end
