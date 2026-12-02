# frozen_string_literal: true

require 'test_helper'

# /library marks the covers of fictions with unread new chapters, orders the shelf by update, and lets the reader
# follow or mute each fiction from its card.
class LibraryNewChaptersTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include NotificationReadersHelper

  setup do
    @reader = users(:user_one)
    @reader.readings.destroy_all
    @older = fictions(:one)
    @newer = chapters(:three).fiction
    @older.update_columns(last_chapter_at: 3.days.ago)
    @newer.update_columns(last_chapter_at: 1.hour.ago)
    [@older, @newer].each do |fiction|
      ReadingProgress.create!(user: @reader, fiction:, chapter: fiction.chapters.order(:number).first, status: :active)
    end
    sign_in @reader
  end

  test 'a fiction with new chapters is marked and says how many and from which' do
    create_notification(@reader, chapters(:one))
    create_notification(@reader, chapters(:two))

    get library_path(section: :active)

    assert_select "li[data-read='false'][data-controller='notification-read']", count: 1
    assert_select "li[data-read='false'] span[data-unread-dot]", count: 1
    assert_select "li[data-read='false'] p", text: '2 нові розділи · від розділу 1'
  end

  test 'a fiction with nothing new has no mark and does not read itself' do
    get library_path(section: :active)

    assert_select 'li[data-read]', count: 0
    assert_select "li[data-controller='notification-read']", count: 0
  end

  test 'the continue button reads the new chapters in the background' do
    notification = create_notification(@reader, chapters(:three))

    get library_path(section: :active)

    assert_select "li[data-notification-read-url-value='#{read_notification_path(notification)}']"
    assert_select "li[data-read='false'] a[data-action='notification-read#mark']"
  end

  test 'the shelf is ordered by the latest update' do
    get library_path(section: :active)

    titles = css_select("li[id^='reading-progress-'] a[href^='/fictions/']:not([href*='#'])")
             .map { |link| link.text.squish }
             .compact_blank

    assert_equal [@newer.title, @older.title], titles
  end

  test 'mark all read is always offered' do
    get library_path(section: :active)

    assert_select "form[action='#{read_all_notifications_path}'] button", text: 'Позначити все прочитаним'
  end

  test 'every card menu offers to stop following, and a muted fiction offers to follow again' do
    NotificationMute.create!(user: @reader, fiction: @older)

    get library_path(section: :active)

    assert_select "#library-follow-#{@newer.id} form[action='#{notification_mutes_path}']"
    assert_select "#library-follow-#{@older.id} form input[name='_method'][value='delete']"
  end

  test 'the page is not cached, since the cards read themselves in the background' do
    get library_path(section: :active)

    assert_equal 'no-store', response.headers['Cache-Control']
    assert_select "meta[name='turbo-cache-control'][content='no-cache']", count: 1
  end

  test 'another reader unread chapters leave the cards alone' do
    create_notification(create_reader('someoneelse'), chapters(:one))

    get library_path(section: :active)

    assert_select 'li[data-read]', count: 0
  end
end
