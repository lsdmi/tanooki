# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class VisibilityHelperTest < ActionView::TestCase
    include Layout::AdultContentHelper

    setup do
      define_singleton_method(:session) { @session ||= {} }
      @chapter = chapters(:one)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.save!
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
    end

    test 'a subscriber can listen to a ready chapter' do
      sign_in_user(users(:user_two), tier: 'supporter')

      assert audiobook_can_listen?(@chapter)
    end

    test 'an entitlement holder can listen to their ready chapter' do
      user = users(:user_two)
      user.update!(buymeacoffee_tier: nil)
      AudiobookEntitlement.create!(user:, chapter: @chapter)
      sign_in_user(user)

      assert audiobook_can_listen?(@chapter)
    end

    test 'catalog span uses the first and last ready chapter' do
      later = chapters(:two)
      later.update!(number: 2, title: 'Другий')

      assert_equal 'Розділ 1 — Розділ 2', audiobook_catalog_span([@chapter, later])
    end

    test 'clock labels keep minutes and seconds' do
      assert_equal '0:08', audiobook_clock_label(8)
      assert_equal '31:36', audiobook_clock_label(1896)
      assert_equal '1:01:01', audiobook_clock_label(3661)
    end

    test 'a reader without access sees the promo link and no player' do
      user = users(:user_two)
      user.update!(buymeacoffee_tier: nil)
      sign_in_user(user)

      assert_not audiobook_can_listen?(@chapter)
      assert audiobook_promo_link?(@chapter)
    end

    private

    def sign_in_user(user, tier: nil)
      user.update!(buymeacoffee_tier: tier) if tier
      define_singleton_method(:current_user) { user }
      define_singleton_method(:user_signed_in?) { true }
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
