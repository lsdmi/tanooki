# frozen_string_literal: true

module ContentFilters
  # Builds a Preference for this request. A signed-in account wins over the guest cookie.
  class Resolver
    COOKIE_KEY = :content_filter
    GUEST_HIDE_EIGHTEEN = 'no18'

    def self.call(user:, cookies:)
      return for_account(user) if user

      for_guest(cookies)
    end

    # Preferences for many accounts in one query, keyed by user id. Notification fan-out uses it so that it never
    # queries the filter once per reader. Same rules as #call for an account.
    def self.for_accounts(user_ids)
      ids = Array(user_ids).uniq
      rows_by_user = account_rows_for(ids).group_by(&:first)
      genre_cache = {}

      ids.index_with do |id|
        build(rows_by_user.fetch(id, []).map { |row| row.drop(1) }, genre_cache)
      end
    end

    def self.for_account(user)
      build(account_rows(user))
    end
    private_class_method :for_account

    def self.build(rows, genre_cache = {})
      return Preference.open if rows.empty?

      keys = package_keys(rows)
      genre_ids = genre_cache.fetch(keys) { genre_cache[keys] = Packages.genre_ids_for(keys) }
      Preference.new(
        max_rating: rows.first.first,
        package_keys: keys,
        hidden_genre_ids: genre_ids,
        hide_ai_translations: hide_ai?(rows)
      )
    end
    private_class_method :build

    def self.account_rows(user)
      User.where(id: user.id)
          .left_outer_joins(:content_filter, :hidden_packages)
          .order(Arel.sql('user_hidden_packages.created_at ASC, user_hidden_packages.id ASC'))
          .pluck('user_content_filters.max_content_rating',
                 'user_hidden_packages.package_key',
                 'users.hide_ai_translations')
    end
    private_class_method :account_rows

    def self.account_rows_for(user_ids)
      return [] if user_ids.empty?

      User.where(id: user_ids)
          .left_outer_joins(:content_filter, :hidden_packages)
          .order(Arel.sql('users.id ASC, user_hidden_packages.created_at ASC, user_hidden_packages.id ASC'))
          .pluck('users.id',
                 'user_content_filters.max_content_rating',
                 'user_hidden_packages.package_key',
                 'users.hide_ai_translations')
    end
    private_class_method :account_rows_for

    def self.package_keys(rows)
      rows.filter_map { |row| row[1] }.uniq.select { |key| Packages.key?(key) }.first(Packages::MAX)
    end
    private_class_method :package_keys

    def self.hide_ai?(rows)
      ActiveModel::Type::Boolean.new.cast(rows.first[2]) == true
    end
    private_class_method :hide_ai?

    def self.for_guest(cookies)
      return Preference.open unless cookies&.signed&.[](COOKIE_KEY) == GUEST_HIDE_EIGHTEEN

      Preference.new(max_rating: 16, hidden_genre_ids: [].freeze)
    end
    private_class_method :for_guest
  end
end
