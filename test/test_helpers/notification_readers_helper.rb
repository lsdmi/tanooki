# frozen_string_literal: true

# Readers and notifications for notification tests. create_reader makes a fresh account with no filter rows, so only
# the behaviour under test can hide a fiction; it is confirmed so it can also sign in.
module NotificationReadersHelper
  def create_reader(label)
    User.create!(name: "Читач #{label}", email: "reader-#{label}@example.com", password: 'password',
                 avatar: avatars(:one), confirmed_at: Time.current)
  end

  def create_notification(user, chapter, read: false, at: Time.current)
    Notification.create!(user:, fiction: chapter.fiction, chapter:, created_at: at, read_at: (Time.current if read))
  end
end
