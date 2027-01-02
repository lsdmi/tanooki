# frozen_string_literal: true

require 'test_helper'

module ContentFilters
  class ResolverTest < ActiveSupport::TestCase
    test 'an account is resolved in one query and ignores the guest cookie' do
      queries = sql_queries do
        preference = Resolver.call(user: users(:user_two), cookies: cookie_jar('no18'))

        assert_nil preference.max_rating
        assert_equal [[genres(:bl).id], ['shelves']], [preference.hidden_genre_ids, preference.package_keys]
      end

      filter_reads = queries.count { |sql| sql.include?('user_content_filters') }

      assert_equal 1, filter_reads
    end

    test 'an account keeps only the oldest package' do
      user = users(:user_two)
      user.hidden_packages.create!(package_key: 'another_world', created_at: 1.day.from_now)

      preference = Resolver.call(user:, cookies: nil)

      assert_equal ['shelves'], preference.package_keys
    end

    test 'an account rating cap is read with its genres' do
      preference = Resolver.call(user: users(:user_one), cookies: cookie_jar('no18'))

      assert_equal 16, preference.max_rating
      assert_empty preference.hidden_genre_ids
    end

    test 'for_accounts gives each reader the same preference as a single lookup' do
      readers = [users(:user_one), users(:user_two), users(:user_one_one_zero)]

      batched = Resolver.for_accounts(readers.map(&:id))

      readers.each do |reader|
        assert_equal Resolver.call(user: reader, cookies: nil), batched.fetch(reader.id), reader.id
      end
    end

    test 'for_accounts reads the filter tables once for the whole set' do
      ids = [users(:user_one).id, users(:user_two).id, users(:user_one_one_zero).id]

      queries = sql_queries { Resolver.for_accounts(ids) }
      filter_reads = queries.count { |sql| sql.include?('user_content_filters') }

      assert_equal 1, filter_reads
    end

    test 'a reader with no row stays open' do
      preference = Resolver.call(user: users(:user_one_one_zero), cookies: cookie_jar('no18'))

      assert_equal 'open', preference.fingerprint
    end

    test 'an account hide AI flag is part of the preference' do
      user = users(:user_one_one_zero)
      user.update!(hide_ai_translations: true)

      preference = Resolver.call(user:, cookies: nil)

      assert_predicate preference, :hide_ai_translations
      assert_predicate preference, :active?
      assert_equal Resolver.for_accounts([user.id]).fetch(user.id), preference
    end

    test 'a guest cookie hides 18+' do
      preference = Resolver.call(user: nil, cookies: cookie_jar(Resolver::GUEST_HIDE_EIGHTEEN))

      assert_equal 16, preference.max_rating
      assert_empty preference.hidden_genre_ids
      assert_match(/\Ar16-[0-9a-f]{8}\z/, preference.fingerprint)
    end

    test 'a missing or unknown guest cookie stays open' do
      assert_equal 'open', Resolver.call(user: nil, cookies: cookie_jar(nil)).fingerprint
      assert_equal 'open', Resolver.call(user: nil, cookies: cookie_jar('everything')).fingerprint
      assert_equal 'open', Resolver.call(user: nil, cookies: nil).fingerprint
    end

    test 'a tampered cookie does not sign and stays open' do
      request = ActionDispatch::TestRequest.create
      request.cookie_jar[:content_filter] = Resolver::GUEST_HIDE_EIGHTEEN

      preference = Resolver.call(user: nil, cookies: request.cookie_jar)

      assert_equal 'open', preference.fingerprint
    end

    test 'a signed guest cookie round-trips' do
      request = ActionDispatch::TestRequest.create
      request.cookie_jar.signed[Resolver::COOKIE_KEY] = Resolver::GUEST_HIDE_EIGHTEEN

      preference = Resolver.call(user: nil, cookies: request.cookie_jar)

      assert_equal 16, preference.max_rating
    end

    private

    def cookie_jar(value)
      jar = Object.new
      signed = { Resolver::COOKIE_KEY => value }
      jar.define_singleton_method(:signed) { signed }
      jar
    end

    def sql_queries(&)
      queries = []
      callback = ->(*, payload) { queries << payload[:sql] unless payload[:name] == 'SCHEMA' }
      ActiveSupport::Notifications.subscribed(callback, 'sql.active_record', &)
      queries
    end
  end
end
