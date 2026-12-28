# frozen_string_literal: true

# User-submitted novel, web-fiction, or fan-fiction work.
class Fiction < ApplicationRecord
  include FictionPresentation
  include FictionRatings
  include FictionListingProgress
  include FictionLicense
  include FictionHikkaSlug
  include FictionHikkaFeed
  include FictionContentRating
  include FictionThanks
  include FictionShowcaseKit
  include Reviewable
  include NormalizesWhitespace

  normalizes_squished :title, :alternative_title, :english_title, :author, :description, :short_description
  include Pagy::Backend
  extend FriendlyId

  include SoftDeletable
  include SearchkickSoftDeletable
  include FictionSearch

  friendly_id :slug_candidates
  searchkick callbacks: SearchkickCallbacks.mode,
             word_start: FictionSearch::WORD_START_FIELDS,
             settings: FictionSearch::SEARCHKICK_SETTINGS
  extend Pagy::Searchkick

  attr_accessor :genre_ids, :scanlator_ids, :user_id

  belongs_to :merged_into, class_name: 'Fiction', optional: true, inverse_of: :merged_sources
  has_many :merged_sources, class_name: 'Fiction', foreign_key: :merged_into_id, inverse_of: :merged_into,
                            dependent: :nullify

  has_many :chapters, dependent: :destroy
  has_many :audiobook_requests, dependent: false
  has_many :comments, as: :commentable, dependent: :destroy
  has_one_attached :banner, service: Rails.configuration.x.public_images.service
  has_one_attached :cover, service: Rails.configuration.x.public_images.service
  has_many :covers, -> { order(:volume_number, :position, :id) },
           class_name: 'FictionCover', dependent: :destroy, inverse_of: :fiction
  has_many :glossary_entries, -> { ordered },
           class_name: 'FictionGlossaryEntry', dependent: :destroy, inverse_of: :fiction
  has_many :fiction_scanlators, dependent: :destroy
  has_many :readings, class_name: 'ReadingProgress', dependent: :destroy
  has_many :notifications, dependent: :delete_all
  has_many :notification_mutes, dependent: :delete_all
  has_many :fiction_ratings, dependent: :destroy
  has_many :scanlators, through: :fiction_scanlators
  has_many :users, through: :scanlators
  has_many :bookshelf_fictions, dependent: :destroy
  has_many :bookshelves, through: :bookshelf_fictions
  include FictionContestEntries
  include FictionTaxonomy

  enum :origin, { nknown: 'невідоме', english: 'англійське', bosnian: 'боснійське', italian: 'італійське',
                  chinese: 'китайське', korean: 'корейське', dutch: 'нідерландське', polish: 'польське',
                  thai: 'тайське', ukrainian: 'українське', french: 'французьке', japanese: 'японське' }

  before_validation :cleanup_scanlator_ids

  validates :cover, presence: true
  validates :scanlator_ids, presence: true
  validates :author, length: { in: 2..50 }
  validates :description, length: { in: 25..1000 }
  validates :short_description, length: { in: 25..120 }, allow_blank: true
  validates :title, length: { in: 3..100 }
  validates :alternative_title, :english_title, length: { maximum: 100 }

  validate :cover_format

  scope :most_reads, lambda {
    readings_join_sql = sanitize_sql_array(
      [
        <<~SQL.squish,
          LEFT JOIN (
            SELECT
              fiction_id,
              COUNT(*) AS recent_readings_count
            FROM reading_progresses
            WHERE reading_progresses.created_at BETWEEN ? AND ?
            GROUP BY fiction_id
          ) AS readings_counts ON readings_counts.fiction_id = fictions.id
        SQL
        1.year.ago,
        Time.current
      ]
    )
    select('fictions.*, COALESCE(recent_readings_count, 0) AS recent_readings_count')
      .joins(readings_join_sql)
      .order(Arel.sql('recent_readings_count DESC, fictions.id ASC'))
  }
  scope :digest_window, lambda { |range|
    where(created_at: range).order(created_at: :desc)
  }

  def slug_candidates
    [title.to_s.downcase]
  end

  private

  def cover_format
    return unless cover.attached?
    return if attachment_changes['cover'].blank?

    return if cover.content_type.in?(CoverImageValidator::ALLOWED_CONTENT_TYPES)

    errors.add(:cover, :invalid_format)
  end

  def cleanup_scanlator_ids
    self.scanlator_ids =
      if scanlator_ids.nil? && persisted? && scanlators.exists?
        scanlators.ids
      else
        scanlator_ids&.compact_blank
      end
  end
end
