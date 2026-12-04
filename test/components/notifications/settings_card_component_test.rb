# frozen_string_literal: true

require 'test_helper'

module Notifications
  class SettingsCardComponentTest < ViewComponent::TestCase
    setup do
      @user = users(:user_two)
      @fiction = fictions(:one)
    end

    test 'notifications on offer to turn everything off' do
      render_card

      assert_text 'Сповіщення увімкнено'
      assert_selector "form[action='/notification_settings'] input[name=notifications_enabled][value=false]",
                      visible: :all
      assert_button 'Вимкнути все'
    end

    test 'notifications off offer to turn them on again' do
      @user.update_column(:notifications_enabled, false)
      render_card

      assert_text 'Сповіщення вимкнено'
      assert_selector 'input[name=notifications_enabled][value=true]', visible: :all
      assert_button 'Увімкнути'
    end

    test 'muted fictions are listed with a way back' do
      mute = NotificationMute.create!(user: @user, fiction: @fiction)
      render_card

      assert_link @fiction.title.squish, href: "/fictions/#{@fiction.to_param}"
      assert_selector "li##{SettingsCardComponent.muted_dom_id(@fiction)} form[action='/notification_mutes/#{mute.id}']"
      assert_button 'Слідкувати знову'
    end

    test 'a mute of another reader is not listed' do
      NotificationMute.create!(user: users(:user_one), fiction: @fiction)
      render_card

      assert_no_selector "li##{SettingsCardComponent.muted_dom_id(@fiction)}"
    end

    test 'without mutes only the empty note is there' do
      render_card

      assert_selector 'ul li', count: 1, text: 'Ви ні за чим не відключали сповіщення'
    end

    private

    def render_card
      render_inline(SettingsCardComponent.new(user: @user))
    end
  end
end
