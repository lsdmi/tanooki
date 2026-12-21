# frozen_string_literal: true

require 'test_helper'

class CalendarGridViewTest < ActionView::TestCase
  helper ApplicationHelper

  helper do
    def calendar_adsense_renderable? = false
  end

  test 'team support link opens the donation page in a new tab' do
    render partial: 'chapters_calendar/calendar_grid',
           locals: { fictions: [day_with(scanlator_bank_url: 'https://send.monobank.ua/jar/abc')],
                     subscriptions_filter_active: false }

    assert_select 'a[href="https://send.monobank.ua/jar/abc"][target="_blank"][rel="noopener noreferrer"]',
                  text: 'Підтримка'
  end

  test 'no support link without a donation url' do
    render partial: 'chapters_calendar/calendar_grid',
           locals: { fictions: [day_with(scanlator_bank_url: nil)], subscriptions_filter_active: false }

    assert_select 'a', text: 'Підтримка', count: 0
  end

  test 'shows a thumbnail cover when the fiction has one' do
    fiction = fictions(:one)
    fiction.cover.attach(valid_cover_upload)

    render partial: 'chapters_calendar/calendar_grid',
           locals: { fictions: [day_with(cover: fiction.cover)], subscriptions_filter_active: false }

    assert_select "a[href='#{fiction_path(fiction.slug)}'][aria-hidden='true'][tabindex='-1'].w-12 picture"
    assert_select '.book-object', count: 0
  end

  test 'mobile day switcher selects the latest day with updates' do
    render partial: 'chapters_calendar/calendar_grid',
           locals: { fictions: [day_with(scanlator_bank_url: nil), day_with(scanlator_bank_url: nil)],
                     subscriptions_filter_active: false }

    assert_select '[role="tab"]', count: 2
    assert_select '[role="tab"][aria-selected="true"]', count: 1
    assert_select '[role="tabpanel"].max-lg\\:hidden', count: 1
  end

  test 'day switcher omits the today label' do
    render partial: 'chapters_calendar/calendar_grid',
           locals: { fictions: [day_with(scanlator_bank_url: nil)], subscriptions_filter_active: false }

    assert_select '[role="tab"]', text: /Сьогодні/, count: 0
  end

  test 'no thumbnail without a cover' do
    render partial: 'chapters_calendar/calendar_grid',
           locals: { fictions: [day_with(cover: nil)], subscriptions_filter_active: false }

    assert_select "a[aria-hidden='true'][tabindex='-1']", count: 0
  end

  private

  def day_with(**update)
    fiction = fictions(:one)
    scanlator = scanlators(:one)
    {
      date: '06.10', day: 'Вівторок',
      updates: [{ chapters_count: 1, chapters_released_at: '12:00',
                  fiction_slug: fiction.slug, fiction_title: fiction.title,
                  scanlator_slug: scanlator.slug, scanlator_title: scanlator.title, **update }]
    }
  end
end
