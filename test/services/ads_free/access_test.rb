# frozen_string_literal: true

require 'test_helper'

module AdsFree
  class AccessTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(buymeacoffee_tier: nil, ads_free_until: nil)
    end

    test 'guest and blank user have no perk' do
      assert_not Access.active?(nil)
    end

    test 'ordinary reader has no perk' do
      assert_not Access.active?(@user)
    end

    test 'supporter membership hides ads' do
      @user.update!(buymeacoffee_tier: 'supporter')

      assert Access.active?(@user)
    end

    test 'patron membership hides ads' do
      @user.update!(buymeacoffee_tier: 'patron')

      assert Access.active?(@user)
    end

    test 'future pass hides ads' do
      @user.update!(ads_free_until: 1.month.from_now)

      assert Access.active?(@user)
    end

    test 'expired pass does not hide ads' do
      @user.update!(ads_free_until: 1.minute.ago)

      assert_not Access.active?(@user)
    end

    test 'pass ending now does not hide ads' do
      freeze_time do
        @user.update!(ads_free_until: Time.current)

        assert_not Access.active?(@user)
      end
    end

    test 'membership still hides ads after the pass expired' do
      @user.update!(buymeacoffee_tier: 'supporter', ads_free_until: 1.day.ago)

      assert Access.active?(@user)
    end

    test 'live pass still hides ads after membership is cancelled' do
      @user.update!(buymeacoffee_tier: nil, ads_free_until: 2.weeks.from_now)

      assert Access.active?(@user)
    end

    test 'admin without membership or pass has no perk' do
      admin = users(:user_one)
      admin.update!(buymeacoffee_tier: nil, ads_free_until: nil)

      assert_not Access.active?(admin)
    end
  end
end
