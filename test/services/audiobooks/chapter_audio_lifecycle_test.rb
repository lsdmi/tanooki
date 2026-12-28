# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class ChapterAudioLifecycleTest < ActiveSupport::TestCase
    setup do
      @previous = ENV.fetch('AUDIOBOOKS_PILOT_FICTION_ID', nil)
      ENV['AUDIOBOOKS_PILOT_FICTION_ID'] = fictions(:one).id.to_s
      @user = users(:user_one)
      @fiction = fictions(:one)
      @chapter = chapters(:one)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.save!
    end

    teardown do
      @previous.nil? ? ENV.delete('AUDIOBOOKS_PILOT_FICTION_ID') : ENV['AUDIOBOOKS_PILOT_FICTION_ID'] = @previous
    end

    test 'a new published pilot chapter becomes next without a pending audio row' do
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
      later = chapters(:two)
      later.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      later.save!
      AttachListenedFile.call(chapter: later, file: mp3_upload, duration_seconds: 8)

      chapter = publish_chapter(number: 41)

      assert_nil chapter.chapter_audio
      assert_equal chapter, Pilot.next_chapter
    end

    test 'editing ready chapter text leaves the file ready' do
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
      digest = @chapter.chapter_audio.content_digest

      persist_edit(@chapter, content: "<p>#{'У тексті змінили два слова. ' * 40}</p>")

      audio = @chapter.reload.chapter_audio

      assert_equal [true, true, digest], [audio.ready?, audio.file.attached?, audio.content_digest]
      assert Delivery.available?(@chapter)
    end

    test 'a draft hides delivery and keeps the file' do
      AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)

      persist_edit(@chapter, intent: 'draft')

      assert_not Delivery.available?(@chapter.reload)
      assert_predicate @chapter.chapter_audio, :ready?
    end

    test 'a license removes the fiction from the pilot queue and refunds requests' do
      user = users(:user_two)
      user.update!(site_credits: 1)
      RequestFiction.call(user:, fiction: @fiction)

      @fiction.update!(licensed_at: Time.current, license_publisher: 'Видавництво Тест')

      assert_equal :licensed, ChapterEligibility.skip_reason(@chapter.reload)
      assert_not Delivery.available?(@chapter)
      assert_equal [1, 0], [user.reload.site_credits, AudiobookRequest.pending.count]
    end

    private

    def publish_chapter(number:)
      chapter = Chapter.new(user: @user)
      Chapters::Persist.call(
        chapter:,
        attributes: persist_attrs(number:),
        intent: 'publish',
        user: @user
      )
      chapter.reload
    end

    def persist_edit(chapter, intent: 'publish', **attrs)
      Chapters::Persist.call(
        chapter:,
        attributes: persist_attrs(number: chapter.number, title: chapter.title, **attrs),
        intent:,
        user: @user
      )
    end

    def persist_attrs(number:, **overrides)
      {
        content: "<p>#{'Текст для озвучки розділу. ' * 40}</p>",
        fiction_id: @fiction.id,
        number:,
        scanlator_ids: [scanlators(:one).id.to_s],
        title: 'Новий розділ'
      }.merge(overrides)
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
