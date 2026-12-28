# frozen_string_literal: true

require 'test_helper'

class ChaptersControllerShowAudiobookTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:user_one)
    @member = users(:user_two)
    @chapter = chapters(:one)
    @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    @chapter.save!
    Audiobooks::AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 1896)
  end

  test 'a listener sees the reader player without a second chapter heading' do
    sign_in @admin

    get chapter_url(@chapter)

    assert_select '#audiobook-player-1[data-audiobook-player-reader-value=true]'
    assert_select '#audiobook-player-1 [data-audiobook-player-target=heading]', count: 0
  end

  test 'the reader player shows time, skip, and a single speed control' do
    sign_in @admin

    get chapter_url(@chapter)

    assert_select '#audiobook-player-1 [data-audiobook-player-target=time]', text: '0:00 / 31:36'
    assert_select '#audiobook-player-1 button[aria-label="Назад на 15 секунд"]'
    assert_select '#audiobook-player-1 button[data-action="click->audiobook-player#cycleSpeed"]', text: '1×'
  end

  test 'the reader toolbar audio button toggles the player instead of jumping to an anchor' do
    sign_in @admin

    get chapter_url(@chapter)

    assert_select 'button[data-controller="audiobook-toolbar"][data-audiobook-toolbar-player-id-value=?]',
                  'audiobook-player-1'
    assert_select 'a[href="#audiobook-player-1"]', count: 0
    assert_select '#audiobook-player-1', text: /Наступний розділ з аудіо/, count: 0
  end

  test 'a signed-in reader without access sees the listen strip and no player' do
    @member.update!(buymeacoffee_tier: nil, site_credits: 0)
    sign_in @member

    get chapter_url(@chapter)

    assert_select '#audiobook-player-1', count: 0
    assert_select '#audiobook-promo-1', text: /Цей розділ можна слухати · 32 хв/
    assert_select '#audiobook-promo-1 a[href=?]', audio_path, text: 'Відкрити аудіо'
  end

  test 'a credit holder can unlock the fiction from a ready chapter' do
    @member.update!(buymeacoffee_tier: nil, site_credits: 1)
    sign_in @member

    get chapter_url(@chapter)

    assert_select '#audiobook-promo-1 button', text: 'Відкрити твір за 1 кредит'
  end

  test 'an unready chapter offers a voice-over request' do
    chapter = chapters(:two)
    chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    chapter.save!
    @member.update!(buymeacoffee_tier: nil, site_credits: 1)
    sign_in @member

    get chapter_url(chapter)

    assert_select '#audiobook-request-2 button', text: 'Запросити озвучку твору'
    assert_select 'a[href="#audiobook-request-2"][aria-label="Запросити озвучку"]'
  end

  test 'a guest sees the listen strip with a login action' do
    get chapter_url(@chapter)

    assert_select '#audiobook-promo-1 a[href=?]', new_user_session_path, text: 'Увійти, щоб слухати'
    assert_select 'a[href="#audiobook-promo-1"][aria-label="Аудіо цього розділу"]'
  end

  test 'an entitlement holder sees the player instead of the listen strip' do
    @member.update!(buymeacoffee_tier: nil)
    AudiobookEntitlement.create!(user: @member, chapter: @chapter)
    sign_in @member

    get chapter_url(@chapter)

    assert_select '#audiobook-player-1'
    assert_select '#audiobook-promo-1', count: 0
  end

  test 'editing ready chapter text keeps the reader player' do
    sign_in @admin
    Chapters::Persist.call(
      chapter: @chapter,
      attributes: {
        content: "<p>#{'У тексті змінили два слова. ' * 40}</p>",
        fiction_id: @chapter.fiction_id,
        number: @chapter.number,
        scanlator_ids: [scanlators(:one).id.to_s],
        title: @chapter.title
      },
      intent: 'publish',
      user: @admin
    )

    get chapter_url(@chapter.reload)

    assert_select '#audiobook-player-1'
  end

  test 'the promo toolbar audio control scrolls to the listen strip' do
    @member.update!(buymeacoffee_tier: nil, site_credits: 0)
    sign_in @member

    get chapter_url(@chapter)

    assert_select 'a[href="#audiobook-promo-1"][aria-label="Аудіо цього розділу"]'
    assert_select '.reader-toolbar a[href=?]', audio_path, count: 0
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
