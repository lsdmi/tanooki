# frozen_string_literal: true

require 'test_helper'

class ChapterAudiosControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:user_one)
    @member = users(:user_two)
    @chapter = chapters(:one)
    @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    @chapter.save!
    Audiobooks::AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
  end

  test 'a supporter gets a ready file' do
    @member.update!(buymeacoffee_tier: 'supporter')
    sign_in @member

    get audio_chapter_url(@chapter)

    assert_audio_ok
  end

  test 'a patron gets a ready file' do
    @member.update!(buymeacoffee_tier: 'patron')
    sign_in @member

    get audio_chapter_url(@chapter)

    assert_audio_ok
  end

  test 'an entitlement on this chapter gets the file' do
    AudiobookEntitlement.create!(user: @member, chapter: @chapter)
    sign_in @member

    get audio_chapter_url(@chapter)

    assert_audio_ok
  end

  test 'a signed-in reader without membership or entitlement is forbidden' do
    sign_in @member

    get audio_chapter_url(@chapter)

    assert_response :forbidden
    assert_empty response.body
  end

  test 'a guest is sent to login' do
    get audio_chapter_url(@chapter)

    assert_redirected_to new_user_session_path
  end

  test 'a chapter without a ready file is not served' do
    sign_in @admin

    get audio_chapter_url(chapters(:two))

    assert_response :not_found
  end

  test 'a licensed hidden chapter is not served' do
    @chapter.fiction.update!(
      licensed_at: 1.day.ago, license_publisher: 'Видавництво Тест', chapters_hidden_at: Time.current
    )
    sign_in @admin

    get audio_chapter_url(@chapter)

    assert_response :not_found
  end

  private

  def assert_audio_ok
    assert_response :success
    assert_equal 'audio/mpeg', response.media_type
  end

  def mp3_upload
    {
      io: file_fixture('chapter_audio.mp3').open,
      filename: 'chapter_audio.mp3',
      content_type: 'audio/mpeg'
    }
  end
end
