# frozen_string_literal: true

require 'test_helper'

class LayoutFragmentCacheTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'guest navbar shows login link' do
    get fictions_path

    assert_response :success
    assert_select 'nav a[href=?]', new_user_session_path, text: 'Увійти'
  end

  test 'guest navbar omits auth dropdown' do
    get fictions_path

    assert_select 'nav #user-dropdown', count: 0
  end

  test 'signed in navbar shows auth dropdown on browse page' do
    sign_in users(:user_one)

    get fictions_path

    assert_response :success
    assert_select 'nav #user-dropdown #accountDropdown2'
  end

  test 'signed in navbar omits guest login link' do
    sign_in users(:user_one)

    get fictions_path

    assert_select 'nav a[href=?]', new_user_session_path, count: 0
  end

  test 'signed in studio navbar includes auth dropdown for morph parity' do
    sign_in users(:user_one)

    get studio_index_path

    assert_response :success
    assert_select 'nav #user-dropdown'
  end

  test 'navbar primary links show text labels on desktop' do
    get fictions_path

    assert_select 'nav[aria-label="Основна навігація"] a[href=?][aria-label=?]', fictions_path, 'Ранобе', text: 'Ранобе'
    assert_select 'nav[aria-label="Основна навігація"] a[href=?][aria-label=?]',
                  calendar_fictions_path, 'Календар', text: 'Календар'
    assert_select 'nav[aria-label="Основна навігація"] a[href=?][aria-label=?]',
                  alphabetical_fictions_path, 'Сховище', text: 'Сховище'
  end

  test 'navbar omits the audio section' do
    get fictions_path

    assert_select 'nav[aria-label="Основна навігація"] a[href=?]', audio_path, count: 0
  end

  test 'mobile tab bar carries the primary sections with icons' do
    get fictions_path

    assert_select 'nav[aria-label="Швидка навігація"] a[href=?] svg', fictions_path, count: 1
    assert_select 'nav[aria-label="Швидка навігація"] a[href=?] span', root_path, text: 'Головна'
    assert_select 'nav[aria-label="Швидка навігація"] a[href=?] svg[viewBox="30 57 203 194"]', root_path
  end

  test 'mobile tab bar lists search and login' do
    get fictions_path

    assert_select 'nav[aria-label="Швидка навігація"] button[aria-label=?]', 'Пошук'
    assert_select 'nav[aria-label="Швидка навігація"] a[href=?]', new_user_session_path, text: 'Увійти'
    assert_select 'nav[aria-label="Швидка навігація"] a[href=?]', alphabetical_fictions_path, count: 0
  end

  test 'mobile tab bar follows home ranobe search chat and login' do
    get fictions_path

    labels = css_select('nav[aria-label="Швидка навігація"] li').map { |item| item.text.squish }

    assert_equal %w[Головна Ранобе Пошук Чат Тема Увійти], labels
  end

  test 'mobile tab bar omits the calendar section' do
    get fictions_path

    assert_select 'nav[aria-label="Швидка навігація"] a[href=?]', calendar_fictions_path, count: 0
    assert_select 'nav[aria-label="Швидка навігація"] button[aria-label=?]', 'Чат'
  end

  test 'signed in mobile tab bar opens a unique account menu' do
    sign_in users(:user_one)

    get fictions_path

    assert_select 'nav[aria-label="Швидка навігація"] #mobile-user-dropdown #mobileAccountDropdown'
    assert_select 'nav[aria-label="Швидка навігація"] turbo-frame#mobile-nav-avatar-dot'
    assert_select '#user-dropdown', count: 1
  end

  test 'top navbar stays on desktop and hides on small screens' do
    get fictions_path

    assert_select 'nav.navbar-bar.hidden.md\\:block'
  end

  test 'mobile tab bar is absent on contest pages that already own a bottom nav' do
    get contest_path(contests(:announced))

    assert_select 'nav[aria-label="Швидка навігація"]', count: 0
  end

  test 'page exposes a skip link to main content' do
    get fictions_path

    assert_select 'a[href="#main-content"]', text: 'Перейти до змісту'
    assert_select 'main#main-content'
  end

  test 'navbar has no ranobe dropdown or contests link' do
    sign_in users(:user_one)

    get fictions_path

    assert_select 'nav[aria-label="Основна навігація"] #ranobeNavButton', count: 0
    assert_select 'nav[aria-label="Основна навігація"] a[href="/contests"]', count: 0
  end

  test 'signed in navbar omits retired mega-menu labels' do
    sign_in users(:user_one)

    get fictions_path

    assert_select 'nav[aria-label="Основна навігація"]', text: /Блоги|Відео|Переклад/, count: 0
  end

  test 'navbar keeps primary nav before toolbar in dom order' do
    get fictions_path

    assert_response :success
    assert_operator response.body.index('aria-label="Основна навігація"'),
                    :<,
                    response.body.index('eCommerceSearchModalButton')
  end
end
