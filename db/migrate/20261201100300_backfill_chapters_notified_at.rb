# frozen_string_literal: true

# Chapters already live for readers must not flood their followers with history, so they are marked as notified.
# Drafts and scheduled chapters stay nil: they are announced when they become live, which is the new-chapter event.
class BackfillChaptersNotifiedAt < ActiveRecord::Migration[8.1]
  def up
    now = connection.quote(Time.current)

    execute <<~SQL.squish
      UPDATE chapters
      SET notified_at = #{now}
      WHERE notified_at IS NULL
        AND status = 'published'
        AND (published_at IS NULL OR published_at <= #{now})
    SQL
  end

  # Nothing to undo: the column is removed by AddNotificationColumns#down, and the marker has no other reader.
  def down; end
end
