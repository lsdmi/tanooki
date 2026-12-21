# frozen_string_literal: true

module ContinueReadingHelper
  def seed_continue_readings(user, count)
    needed = count - user.readings.active.count
    needed.times { |index| create_continue_reading(user, index) }
  end

  def create_continue_reading(user, index)
    fiction = Fiction.create!(continue_fiction_attrs(index))
    chapter = Chapter.create!(continue_chapter_attrs(fiction, user))
    ReadingProgress.create!(user:, fiction:, chapter:, status: :active)
  end

  def continue_fiction_attrs(index)
    {
      title: "Continue Rail #{index}",
      author: 'Test Author',
      description: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
      scanlator_ids: [scanlators(:one).id],
      cover: valid_cover_upload
    }
  end

  def continue_chapter_attrs(fiction, user)
    {
      fiction:,
      user:,
      title: 'Chapter 1',
      number: 1,
      content: 'a' * 500,
      scanlator_ids: [scanlators(:one).id]
    }
  end
end
