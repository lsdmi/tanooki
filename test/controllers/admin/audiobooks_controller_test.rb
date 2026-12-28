# frozen_string_literal: true

require 'test_helper'

module Admin
  class AudiobooksControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers

    setup do
      @admin = users(:user_one)
      @member = users(:user_two)
      @member.update!(site_credits: 1)
      @chapter = chapters(:three)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.scanlator_ids = [scanlators(:one).id]
      @chapter.save!
      Audiobooks::RequestFiction.call(user: @member, fiction: @chapter.fiction)
    end

    test 'an admin sees a paid fiction request' do
      sign_in @admin

      get admin_audiobooks_url

      assert_response :success
      assert_select 'h3', text: /#{Regexp.escape(@chapter.fiction.title)}/
      assert_select 'a', text: @member.name
    end

    test 'an admin sees the queue trace' do
      sign_in @admin

      get admin_audiobooks_url

      assert_select 'p', text: /Черга: 1 · готово 0 · не вдалось 0 · цього місяця 0 знаків/
    end

    test 'a member cannot open the admin queue' do
      sign_in @member

      get admin_audiobooks_url

      assert_redirected_to root_path
    end

    test 'an admin uploads a listened fixture mp3 and the chapter becomes ready' do
      sign_in @admin

      post upload_admin_audiobooks_url, params: {
        chapter_id: @chapter.id,
        chapter_audio: { file: fixture_file_upload('chapter_audio.mp3', 'audio/mpeg'), duration_seconds: 9 }
      }

      assert_redirected_to admin_audiobooks_path
      assert_uploaded_ready
    end

    test 'an admin grants pending requesters the ready snapshot' do
      Audiobooks::AttachListenedFile.call(
        chapter: @chapter, file: mp3_upload, duration_seconds: 8
      )
      sign_in @admin

      post fulfill_admin_audiobooks_url, params: { fiction_id: @chapter.fiction_id }

      assert_redirected_to admin_audiobooks_path
      assert_predicate AudiobookRequest.find_by!(fiction: @chapter.fiction, user: @member), :fulfilled?
      assert AudiobookEntitlement.exists?(user: @member, chapter: @chapter)
    end

    private

    def assert_uploaded_ready
      audio = @chapter.reload.chapter_audio

      assert_predicate audio, :ready?
      assert_equal [true, 9], [audio.file.attached?, audio.duration_seconds]
      assert_predicate AudiobookRequest.find_by!(fiction: @chapter.fiction, user: @member), :pending?
    end

    def mp3_upload
      {
        io: file_fixture('chapter_audio.mp3').open,
        filename: 'chapter_audio.mp3',
        content_type: 'audio/mpeg'
      }
    end
  end
end
