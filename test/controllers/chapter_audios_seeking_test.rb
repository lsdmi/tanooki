# frozen_string_literal: true

require 'test_helper'

class ChapterAudiosSeekingTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @member = users(:user_two)
    @member.update!(buymeacoffee_tier: 'supporter')
    @chapter = chapters(:one)
    @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    @chapter.save!
    Audiobooks::AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
    sign_in @member
  end

  test 'someone elses draft chapter is not served' do
    draft = chapters(:two)
    draft.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    draft.save!
    Audiobooks::AttachListenedFile.call(chapter: draft, file: mp3_upload, duration_seconds: 8)
    draft.update!(status: :draft)

    get audio_chapter_url(draft)

    assert_response :not_found
  end

  test 'range requests return a partial audio body' do
    get audio_chapter_url(@chapter), headers: { 'Range' => 'bytes=0-1' }

    assert_partial_audio
  end

  test 'an 18+ chapter stays closed until the age gate is acknowledged' do
    @chapter.fiction.update!(content_rating: :eighteen)

    get audio_chapter_url(@chapter)

    assert_response :forbidden
  end

  private

  def assert_partial_audio
    size = file_fixture('chapter_audio.mp3').size

    assert_response :partial_content
    assert_equal "bytes 0-1/#{size}", response.headers['Content-Range']
    assert_equal 2, response.body.bytesize
  end

  def mp3_upload
    {
      io: file_fixture('chapter_audio.mp3').open,
      filename: 'chapter_audio.mp3',
      content_type: 'audio/mpeg'
    }
  end
end
