# frozen_string_literal: true

module Library
  # What a page of /library rows needs besides the reading itself: the unread new chapters per fiction (the mark on the
  # cover) and the reader's mute, if any (the bell). One query each, however many rows the page has.
  class FollowState
    def initialize(user, readings)
      fiction_ids = readings.map(&:fiction_id)
      @updates = Notifications::UnreadByFiction.new(user).for_fictions(fiction_ids)
      @mutes = user.notification_mutes.where(fiction_id: fiction_ids).index_by(&:fiction_id)
    end

    def update_for(reading)
      @updates[reading.fiction_id]
    end

    def mute_for(reading)
      @mutes[reading.fiction_id]
    end
  end
end
