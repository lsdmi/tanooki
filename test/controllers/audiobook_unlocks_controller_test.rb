# frozen_string_literal: true

require 'test_helper'

class AudiobookUnlocksControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @member = users(:user_two)
    @member.update!(site_credits: 1, buymeacoffee_tier: nil)
    @chapter = chapters(:one)
    @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    @chapter.save!
    Audiobooks::AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
  end

  test 'spending one credit opens the ready fiction' do
    sign_in @member

    post audio_unlocks_url, params: { fiction_id: @chapter.fiction_id }

    assert_redirected_to audio_path
    assert_equal 0, @member.reload.site_credits
    assert AudiobookEntitlement.exists?(user: @member, chapter: @chapter)
  end

  test 'repeat unlock of the same fiction does not spend again' do
    Audiobooks::UnlockFiction.call(user: @member, fiction: @chapter.fiction)
    @member.update!(site_credits: 1)
    sign_in @member

    post audio_unlocks_url, params: { fiction_id: @chapter.fiction_id }

    assert_equal 1, @member.reload.site_credits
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
