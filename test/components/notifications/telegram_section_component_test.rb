# frozen_string_literal: true

require 'test_helper'

module Notifications
  class TelegramSectionComponentTest < ViewComponent::TestCase
    include TelegramBotHelper

    setup do
      configure_bot
      @user = users(:user_two)
    end

    teardown { unconfigure_bot }

    test 'is absent while the bot is not configured' do
      unconfigure_bot
      render_section

      assert_no_selector 'section'
    end

    test 'offers to connect when nothing is linked' do
      render_section

      assert_selector "form[action='/telegram_link'] button", text: 'Підключити Telegram'
    end

    test 'shows the link to the bot right after it is issued' do
      render_section(deep_link: 'https://t.me/baka_test_bot?start=abc')

      assert_link 'Відкрити бота', href: 'https://t.me/baka_test_bot?start=abc'
      assert_text 'Посилання діє 15 хвилин'
    end

    test 'a connected chat can be disconnected' do
      active_link(@user)
      render_section

      assert_text 'Telegram підключено'
      assert_selector "form[action='/telegram_link'] input[name=_method][value=delete]", visible: :all
      assert_button 'Відключити'
    end

    test 'says the digest is paused while notifications are off' do
      active_link(@user)
      @user.update_column(:notifications_enabled, false)
      render_section

      assert_text 'сповіщення вимкнені'
    end

    private

    def render_section(deep_link: nil)
      render_inline(TelegramSectionComponent.new(user: @user.reload, deep_link:))
    end
  end
end
