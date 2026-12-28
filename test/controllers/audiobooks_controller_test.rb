# frozen_string_literal: true

require 'test_helper'

class AudiobooksControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:user_one)
    @member = users(:user_two)
    @chapter = chapters(:one)
    @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    @chapter.save!
    Audiobooks::AttachListenedFile.call(chapter: @chapter, file: mp3_upload, duration_seconds: 8)
  end

  test 'a guest sees the promo without a chapter file' do
    get audio_url

    assert_response :success
    assert_select 'h2', text: 'В’ячеслав Скорик'
    assert_select 'audio[src=?]', audio_chapter_path(@chapter), count: 0
  end

  test 'a guest sees why audio is paid' do
    get audio_url

    assert_select 'p', text: /Озвучка кожного розділу коштує грошей, тому аудіо платне/
    assert_select 'p', text: /Текст творів лишається безкоштовним/
  end

  test 'a guest sees login and the closed catalog without a player' do
    get audio_url

    assert_select 'a[href=?]', new_user_session_path, text: 'Увійти'
    assert_select 'h3', text: @chapter.fiction.title
    assert_select 'a[href=?]', fiction_path(@chapter.fiction), text: @chapter.fiction.title
  end

  test 'a subscriber sees the player for a ready chapter' do
    @member.update!(buymeacoffee_tier: 'supporter')
    sign_in @member

    get audio_url

    assert_response :success
    assert_select 'button[data-audiobook-player-url-param=?]', audio_chapter_path(@chapter)
    assert_select '#audiobook-library-player'
  end

  test 'the library player keeps chapter headings and compact controls' do
    @member.update!(buymeacoffee_tier: 'supporter')
    sign_in @member

    get audio_url

    assert_select '#audiobook-library-player [data-audiobook-player-target=heading]'
    assert_select '#audiobook-library-player button[data-action="click->audiobook-player#cycleSpeed"]'
  end

  test 'an entitlement holder can play their ready chapter' do
    AudiobookEntitlement.create!(user: @member, chapter: @chapter)
    sign_in @member

    get audio_url

    assert_response :success
    assert_select 'button[data-audiobook-player-url-param=?]', audio_chapter_path(@chapter)
    assert_select '#audiobook-library-player'
  end

  test 'a signed-in reader without credit sees the closed catalog' do
    @member.update!(site_credits: 0, buymeacoffee_tier: nil)
    sign_in @member

    get audio_url

    assert_response :success
    assert_select 'h2', text: 'Бібліотека закрита', count: 0
    assert_select 'h3', text: @chapter.fiction.title
  end

  test 'a reader without credit sees one subscription action and a credit support link' do
    @member.update!(site_credits: 0, buymeacoffee_tier: nil)
    sign_in @member

    get audio_url

    assert_select 'a', text: 'Підтримати на Buy Me a Coffee', count: 1
    assert_select 'a', text: 'Підтримати, щоб отримати кредит'
    assert_select 'p', text: /1 кредит ≈ 150 грн/
  end

  test 'the audio page settles pending requests without unused user preload' do
    @member.update!(site_credits: 0, buymeacoffee_tier: nil)
    AudiobookRequest.create!(user: @member, fiction: @chapter.fiction)
    sign_in @admin

    get audio_url

    assert_response :success
  end

  test 'a reader with credit can unlock a ready fiction from the catalog' do
    @member.update!(site_credits: 1, buymeacoffee_tier: nil)
    sign_in @member

    get audio_url

    assert_select 'form[action=?]', audio_unlocks_path
    assert_select 'button', text: 'Відкрити твір за 1 кредит'
    assert_select 'h2', text: '1 кредит — твір або заявка'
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
