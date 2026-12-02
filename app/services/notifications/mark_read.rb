# frozen_string_literal: true

module Notifications
  # Marks a reader's unread notifications read in one UPDATE. A /library card folds a fiction into one mark, so opening
  # the card reads the whole fiction; "read all" reads everything, including fictions on other pages and shelves.
  class MarkRead
    def self.fiction(user, fiction_id)
      new(user).fiction(fiction_id)
    end

    def self.all(user)
      new(user).all
    end

    def initialize(user)
      @user = user
    end

    def fiction(fiction_id)
      stamp(unread.where(fiction_id:))
    end

    def all
      stamp(unread)
    end

    private

    def unread
      Notification.where(user_id: @user.id).unread
    end

    # update_all on purpose: one statement for the whole set, and a read stamp needs no validations or callbacks.
    def stamp(scope)
      scope.update_all(read_at: Time.current)
    end
  end
end
