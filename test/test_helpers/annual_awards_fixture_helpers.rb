# frozen_string_literal: true

# Builds annual-awards rows directly so each test controls every date. Fixture rows carry "now" timestamps, which
# would land in whatever year the suite runs in, so park_fixture_rows! takes them out of the awards first.
module AnnualAwardsFixtureHelpers
  ZONE = 'Europe/Kyiv'

  def park_fixture_rows!
    Chapter.unscoped.update_all(status: 'draft')
    Fiction.unscoped.update_all(deleted_at: Time.current)
    ReadingProgress.update_all(status: ReadingProgress.statuses.fetch('postponed'))
    Comment.update_all(created_at: kyiv(2020, 1, 1))
    User.update_all(created_at: kyiv(2020, 1, 1))
  end

  def kyiv(*)
    Time.find_zone!(ZONE).local(*)
  end

  # Flags: merged_into (fiction), hidden (license hides chapters), deleted_at (time).
  def annual_fiction(created_at: kyiv(2026, 3, 1), genres: [], content_rating: :everyone, **flags)
    seq = next_annual_seq
    fiction = Fiction.new(
      slug: "annual-fiction-#{seq}", title: "Твір #{seq}", author: 'Автор', views: 0,
      description: 'Опис твору достатньої довжини для тесту.', content_rating:,
      merged_into_id: flags[:merged_into]&.id, chapters_hidden_at: (created_at if flags[:hidden]),
      deleted_at: flags[:deleted_at], created_at:, updated_at: created_at
    )
    fiction.save!(validate: false)
    genres.each { |genre| FictionGenre.create!(fiction:, genre:) }
    fiction
  end

  def annual_scanlator
    seq = next_annual_seq
    scanlator = Scanlator.new(title: "Команда #{seq}", slug: "annual-team-#{seq}", description: 'Команда перекладу')
    scanlator.save!(validate: false)
    scanlator
  end

  def annual_chapter(fiction, created_at:, published_at: nil, status: 'published', scanlators: [])
    seq = next_annual_seq
    chapter = Chapter.new(
      slug: "annual-chapter-#{seq}", title: "Розділ #{seq}", number: seq, fiction:, user: users(:user_one),
      published_at:, status:, created_at:, updated_at: created_at
    )
    chapter.save!(validate: false)
    scanlators.each { |scanlator| ChapterScanlator.create!(chapter:, scanlator:) }
    chapter
  end

  # Each subscription needs its own reader: reading_progresses has a unique (user, fiction) pair and a foreign key
  # to users, so the readers are real rows.
  def annual_subscriptions(fiction, count, created_at: kyiv(2026, 6, 1), status: 'active')
    return if count.zero?

    rows = annual_user_ids(count).map do |user_id|
      {
        user_id:, fiction_id: fiction.id, chapter_id: chapters(:one).id,
        status: ReadingProgress.statuses.fetch(status), completed_count: 0, created_at:, updated_at: created_at
      }
    end
    ReadingProgress.insert_all(rows)
  end

  # Attaches through the attachment row: `cover.attach` re-saves the fiction, and fiction validations would drop it.
  def attach_annual_cover(fiction)
    blob = ActiveStorage::Blob.create_and_upload!(io: File.open(file_fixture('cover_valid.webp')),
                                                  filename: 'cover.webp', content_type: 'image/webp')
    ActiveStorage::Attachment.create!(name: 'cover', record: fiction, blob:)
  end

  def annual_read(chapter, user:, completed_at:)
    ReadingChapterRead.create!(user:, fiction: chapter.fiction, chapter:, completed_at:, source: 'scroll')
  end

  def annual_thank(chapter, user:, created_at:)
    ChapterThank.insert_all([{ user_id: user.id, chapter_id: chapter.id, created_at:, updated_at: created_at }])
  end

  def annual_review(fiction, created_at:)
    FictionReview.insert_all(
      [{ comment_id: comments(:comment_fiction).id, user_id: users(:user_one).id, fiction_id: fiction.id,
         created_at:, updated_at: created_at }]
    )
  end

  private

  def next_annual_seq
    @annual_seq = (@annual_seq || 0) + 1
  end

  def annual_user_ids(count)
    now = Time.current
    rows = Array.new(count) do
      id = (@annual_user_id = (@annual_user_id || 50_000) + 1)
      { id:, email: "annual#{id}@example.test", name: "annual#{id}", encrypted_password: '',
        notifications_enabled: true, created_at: now, updated_at: now }
    end
    User.insert_all(rows)
    rows.pluck(:id)
  end
end
