# frozen_string_literal: true

# Listing-progress columns: live chapter_count vs optional editor-only expected_chapters.
# Badge is derived from stored facts — nothing writes a status.
module FictionListingProgress
  extend ActiveSupport::Concern

  STALE_AFTER = 90.days

  RELEASES = %w[ongoing paused finished].freeze

  LISTING_STATE_LABELS = {
    finished: 'Завершено',
    paused: 'Призупинено',
    stale: 'Без оновлень',
    announced: 'Анонсовано',
    ongoing: 'Видається'
  }.freeze
  # Cutting «Без оновлень» to six letters leaves «Без он.».
  LISTING_STATE_SHORT_LABELS = { stale: 'Без онов.', paused: 'Призуп.' }.freeze

  included do
    before_validation :normalize_expected_chapters

    validates :chapter_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
    validates :expected_chapters, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
    validate :expected_chapters_at_least_chapter_count, if: :will_save_change_to_expected_chapters?
    validate :paused_at_requires_chapters

    scope :finished, -> { where.not(completed_at: nil).where(paused_at: nil) }
    # Unfinished works first, completed ones sink to the end of the list.
    scope :finished_last, -> { order(Arel.sql("#{quoted_table_name}.completed_at IS NOT NULL")) }
    scope :live, lambda {
      where(completed_at: nil, paused_at: nil).where.not(chapter_count: 0).where(last_chapter_at: STALE_AFTER.ago..)
    }
    scope :announced, lambda {
      table = arel_table
      where(completed_at: nil, paused_at: nil).where(table[:chapter_count].eq(0).or(table[:last_chapter_at].eq(nil)))
    }
    scope :stale, lambda {
      where(completed_at: nil, paused_at: nil)
        .where.not(chapter_count: 0)
        .where(arel_table[:last_chapter_at].lt(STALE_AFTER.ago))
    }
    scope :fresh_for_promo, -> { finished.or(live) }
  end

  def listing_state
    return :finished if completed_at
    return :paused if paused_at && chapter_count.positive?
    return :announced if chapter_count.zero? || last_chapter_at.blank?
    return :stale if last_chapter_at < STALE_AFTER.ago

    :ongoing
  end

  def listing_state_label
    LISTING_STATE_LABELS.fetch(listing_state)
  end

  # Form value for the release radios. Finished wins when both timestamps are set.
  def listing_release
    return 'finished' if completed_at
    return 'paused' if paused_at

    'ongoing'
  end

  def listing_state_label_short
    return LISTING_STATE_SHORT_LABELS[listing_state] if LISTING_STATE_SHORT_LABELS.key?(listing_state)

    label = listing_state_label
    label.length > 6 ? "#{label[0, 6]}." : label
  end

  private

  def normalize_expected_chapters
    return if expected_chapters.nil?

    self.expected_chapters = nil if expected_chapters.to_i.zero?
  end

  def expected_chapters_at_least_chapter_count
    return if expected_chapters.nil?
    return if expected_chapters >= chapter_count

    errors.add(:expected_chapters, :greater_than_or_equal_to, count: chapter_count)
  end

  def paused_at_requires_chapters
    return unless will_save_change_to_paused_at?
    return if paused_at.blank?
    return if chapter_count.to_i.positive?

    errors.add(:paused_at, :requires_chapters)
  end
end
