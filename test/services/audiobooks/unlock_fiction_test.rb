# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class UnlockFictionTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(site_credits: 1, buymeacoffee_tier: nil)
      @first = chapters(:one)
      @second = chapters(:two)
      prepare_chapter(@first)
      prepare_chapter(@second)
      AttachListenedFile.call(chapter: @first, file: mp3_upload, duration_seconds: 8)
      AttachListenedFile.call(chapter: @second, file: mp3_upload, duration_seconds: 8)
    end

    test 'spends one credit and opens every ready chapter of the fiction' do
      result = UnlockFiction.call(user: @user, fiction: @first.fiction)

      assert result.ok
      assert_equal [true, true], entitled_pair
      assert_equal [0, 'spend_audiobook_fiction'], spent_fiction
    end

    test 'repeat unlock of the same ready snapshot does not spend again' do
      UnlockFiction.call(user: @user, fiction: @first.fiction)
      @user.update!(site_credits: 1)

      result = UnlockFiction.call(user: @user.reload, fiction: @first.fiction)

      assert result.ok
      assert_equal 1, @user.reload.site_credits
    end

    test 'a later ready chapter stays closed after the first unlock' do
      UnlockFiction.call(user: @user, fiction: @first.fiction)
      later = create_later_chapter
      AttachListenedFile.call(chapter: later, file: mp3_upload, duration_seconds: 8)

      assert_not AudiobookEntitlement.exists?(user: @user, chapter: later)
    end

    test 'a second unlock opens chapters that became ready later' do
      UnlockFiction.call(user: @user, fiction: @first.fiction)
      later = create_later_chapter
      AttachListenedFile.call(chapter: later, file: mp3_upload, duration_seconds: 8)
      @user.update!(site_credits: 1)

      result = UnlockFiction.call(user: @user.reload, fiction: @first.fiction)

      assert result.ok
      assert_equal [0, true], [@user.reload.site_credits, AudiobookEntitlement.exists?(user: @user, chapter: later)]
    end

    test 'refuses a fiction without ready audio' do
      result = UnlockFiction.call(user: @user, fiction: fictions(:two))

      assert_not result.ok
      assert_equal 1, @user.reload.site_credits
    end

    private

    def prepare_chapter(chapter)
      chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      chapter.save!
    end

    def entitled_pair
      [
        AudiobookEntitlement.exists?(user: @user, chapter: @first),
        AudiobookEntitlement.exists?(user: @user, chapter: @second)
      ]
    end

    def spent_fiction
      [@user.reload.site_credits, @user.site_credit_ledger_entries.last.reason]
    end

    def create_later_chapter
      chapter = Chapter.new(later_chapter_attrs)
      chapter.scanlator_ids = [scanlators(:one).id]
      chapter.save!
      chapter
    end

    def later_chapter_attrs
      {
        fiction: @first.fiction, user: @first.user, title: 'Пізніший', number: 3,
        status: :published, content: "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      }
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
