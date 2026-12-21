# frozen_string_literal: true

require 'test_helper'

class FictionsChaptersTabHeaderTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    @user = users(:user_one)
    ReadingChapterRead.where(user: @user).delete_all
    sign_in @user
  end

  test 'the sort toggle keeps its label for a compact phone row' do
    get fiction_url(@fiction)

    assert_select '#toggle-fictions-order .max-md\\:sr-only', text: 'Новіші'
  end

  test 'header shows the chapter count, the latest chapter and the current sort' do
    get fiction_url(@fiction)

    latest = Library::ChapterCatalog.ordered_chapters_desc(@fiction, viewer: @user).first
    count = Library::ChapterCatalog.chapters_size(@fiction, viewer: @user)
    latest_line = "Останній розділ: #{Chapters::Formatting.chapter_ref(latest)} · " \
                  "#{I18n.l(latest.public_at, format: :shortest)}"

    assert_select '#sort-chapters p', text: I18n.t('fictions.chapters_tab.count', count:)
    assert_select '#sort-chapters p', text: latest_line
    assert_select '#toggle-fictions-order[title=?]', 'Показати від першого розділу', text: /Новіші/
  end

  test 'toggle_order relabels the sort toggle' do
    post toggle_order_fiction_path(@fiction, order: :desc),
         headers: { 'Accept' => 'text/vnd.turbo-stream.html' }

    assert_includes response.body, 'Старіші'
    assert_includes response.body, 'title="Показати від останнього розділу"'
  end

  test 'section EPUB download is an icon button with a screen-reader label' do
    get fiction_url(@fiction)

    assert_select '#sort-chapters [data-epub-download-target="button"][title="Завантажити цей том в EPUB"] .sr-only',
                  text: 'Завантажити цей том в EPUB'
  end

  test 'a finished fiction shows the whole-fiction EPUB button with its version note' do
    @fiction.update_columns(completed_at: 1.day.ago)

    get fiction_url(@fiction)

    assert_select "#sort-chapters [data-controller='epub-download'] button", text: /Весь твір в EPUB/
  end

  test 'the whole-fiction button points at the fiction download and says the file is built on demand' do
    @fiction.update_columns(completed_at: 1.day.ago)

    get fiction_url(@fiction)

    assert_select "[data-epub-download-url-value='#{epub_fiction_downloads_path(fiction_id: @fiction.slug)}']"
    assert_select '#sort-chapters span', text: 'Файл буде зібрано при завантаженні'
  end

  test 'an unfinished fiction has no whole-fiction button' do
    get fiction_url(@fiction)

    assert_select '#sort-chapters button', text: /Весь твір в EPUB/, count: 0
  end

  test 'a guest has no whole-fiction button' do
    @fiction.update_columns(completed_at: 1.day.ago)
    sign_out @user

    get fiction_url(@fiction)

    assert_select '#sort-chapters button', text: /Весь твір в EPUB/, count: 0
  end

  test 'the kill switch hides the whole-fiction button' do
    @fiction.update_columns(completed_at: 1.day.ago)
    ENV[Books::FictionEpubEligibility::KILL_SWITCH_ENV] = 'true'

    get fiction_url(@fiction)

    assert_select '#sort-chapters button', text: /Весь твір в EPUB/, count: 0
  ensure
    ENV.delete(Books::FictionEpubEligibility::KILL_SWITCH_ENV)
  end
end
