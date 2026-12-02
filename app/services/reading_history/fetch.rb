# frozen_string_literal: true

module ReadingHistory
  # Loads a user's readings with fiction and scanlator data for the library history UI.
  class Fetch
    def initialize(user)
      @user = user
    end

    def call
      @user.readings.includes(
        chapter: :fiction,
        fiction: [{ cover_attachment: :blob }, { scanlators: { avatar_attachment: :blob } }]
      ).order(updated_at: :desc)
    end
  end
end
