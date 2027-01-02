# frozen_string_literal: true

module Notifications
  # Which of these readers may be notified about this fiction. Mirrors what the site shows them: the 18+ age gate and
  # the account content filter. Makes a constant number of queries however many readers it is given.
  class ReaderVisibility
    def self.call(user_ids:, fiction:)
      ids = Array(user_ids)
      ids = adult_acknowledged_ids(ids) if fiction.age_gated?
      return ids if ids.empty?

      filter_by_preference(ids, fiction)
    end

    def self.filter_by_preference(ids, fiction)
      preferences = ContentFilters::Resolver.for_accounts(ids)
      visible_by_preference = {}

      ids.select do |id|
        preference = preferences.fetch(id).with(hide_ai_translations: false)
        next true unless preference.active?

        visible_by_preference.fetch(preference) do
          visible_by_preference[preference] = preference.apply(Fiction.where(id: fiction.id)).exists?
        end
      end
    end
    private_class_method :filter_by_preference

    def self.adult_acknowledged_ids(ids)
      User.where(id: ids).where.not(adult_content_acknowledged_at: nil).pluck(:id)
    end
    private_class_method :adult_acknowledged_ids
  end
end
