# frozen_string_literal: true

module Notifications
  # Unread new-chapter notifications per fiction, for the update marks on the /library covers. Only what the reader can
  # still open counts: joins(:fiction, :chapter) drops rows whose fiction or chapter was deleted, and released drops
  # chapters that went back to draft or were rescheduled.
  class UnreadByFiction
    # `notification_id` is any one unread row of the fiction; opening it reads them all (MarkRead.fiction).
    # `from_number` is the number of the oldest unread chapter: «2 нові розділи · від розділу 85».
    Entry = Data.define(:count, :notification_id, :from_number)

    def initialize(user)
      @user = user
    end

    # One query for a page of fictions: { fiction_id => Entry } for the ones with something unread.
    def for_fictions(fiction_ids)
      return {} if fiction_ids.empty?

      rows = unread.where(fiction_id: fiction_ids).group('notifications.fiction_id')
                   .pluck('notifications.fiction_id', Arel.sql('COUNT(*)'), Arel.sql('MIN(notifications.id)'),
                          Arel.sql('MIN(chapters.number)'))
      rows.to_h do |fiction_id, count, id, number|
        [fiction_id, Entry.new(count:, notification_id: id, from_number: number)]
      end
    end

    # The same unread rows, newer than a notification id (what a Telegram digest has not announced yet).
    def after(notification_id)
      unread.where('notifications.id > ?', notification_id)
    end

    private

    def unread
      Notification.where(user_id: @user.id).unread.joins(:fiction, :chapter).merge(Chapter.released)
    end
  end
end
