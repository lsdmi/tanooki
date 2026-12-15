# frozen_string_literal: true

require 'test_helper'

module SiteAnnouncements
  class GuestCookieTest < ActiveSupport::TestCase
    test 'round-trips dismissed ids through a signed cookie jar' do
      jar = ActionDispatch::Request.new(Rails.application.env_config.dup).cookie_jar

      GuestCookie.write(jar, [3, 7, 3])

      assert_equal [3, 7], GuestCookie.read(jar)
    end

    test 'add appends an id' do
      jar = ActionDispatch::Request.new(Rails.application.env_config.dup).cookie_jar
      GuestCookie.write(jar, [1])
      GuestCookie.add(jar, 2)

      assert_equal [1, 2], GuestCookie.read(jar)
    end
  end
end
