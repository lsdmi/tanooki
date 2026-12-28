# frozen_string_literal: true

# A single installment of a {Fiction} work.
class Chapter < ApplicationRecord
  include NormalizesWhitespace

  extend FriendlyId
  include SoftDeletable
  include Draftable
  include Thankable
  include ChapterContentStats
  include ChapterAudiobook

  normalizes_squished :title
  friendly_id :slug_candidates

  attr_accessor :scanlator_ids, :scanlator_ids_for_stats_cache

  CREATED_VIA = %w[web api mcp].freeze

  belongs_to :fiction
  belongs_to :user
  belongs_to :api_token, optional: true
  has_rich_text :content
  # Blobs linked from the body by URL. Blobs are never purged with the chapter: another
  # chapter may link the same URL, so Chapters::PurgeOrphanImagesJob removes unused ones.
  has_many_attached :images, service: Rails.configuration.x.chapter_images.service, dependent: false
  has_many :chapter_scanlators, dependent: :destroy
  has_many :revisions, class_name: 'ChapterRevision', dependent: :destroy
  has_many :comments, as: :commentable, dependent: :destroy
  has_many :paragraph_reports, dependent: :delete_all
  has_many :readings, class_name: 'ReadingProgress', dependent: :destroy
  has_many :notifications, dependent: :delete_all
  has_many :scanlator_chapter_posts, dependent: :delete_all
  has_many :scanlators, through: :chapter_scanlators
  has_many :users, through: :scanlators

  before_validation :cleanup_scanlator_ids

  validates :scanlator_ids, presence: true
  validates :content, length: { minimum: 500 }, unless: :draft?
  validates :number, numericality: { greater_than_or_equal_to: 0 }
  validates :volume_number, numericality: { greater_than_or_equal_to: 0 }, allow_blank: true
  validates :title, length: { maximum: 100 }
  validates :created_via, inclusion: { in: CREATED_VIA }, allow_nil: true

  # When set, this is the moment a published chapter becomes visible to everyone (nil = live on save).
  validate :published_at_not_in_the_past

  scope :by_user_scanlators, ->(user) { joins(:scanlators).where(scanlators: { id: user.scanlators.ids }) }
  # Live for readers now: not a draft, and no schedule or published_at has passed.
  scope :released, lambda {
    t = arel_table
    published.where(t[:published_at].eq(nil).or(t[:published_at].lteq(Time.current)))
  }

  # Stamping Time.current in Persist can be a few ms "in the past" by validation time.
  PUBLISHED_AT_NOW_LEEWAY = 2.seconds
  # SQL fragment (qualified for joins): wall-clock moment a chapter became public on the site.
  PUBLIC_TIME_SQL = 'COALESCE(chapters.published_at, chapters.created_at)'

  scope :order_by_public_time, lambda { |direction = :desc|
    dir = direction.to_s.downcase == 'asc' ? 'ASC' : 'DESC'
    order(Arel.sql("#{PUBLIC_TIME_SQL} #{dir}"))
  }

  scope :ordered_by_volume_and_number, lambda {
    order(Arel.sql("COALESCE(volume_number, 0), number, #{PUBLIC_TIME_SQL}"))
  }

  delegate :author, :cover, to: :fiction

  def license_hidden?
    return false unless fiction&.licensed?

    fiction.license_readable_chapter_ids.exclude?(id)
  end

  before_destroy :capture_scanlator_ids_for_stats_cache
  after_commit :invalidate_scanlator_stats_cache, on: %i[create update destroy]

  def display_title
    header = ''
    header += "Том #{Chapters::Formatting.format_decimal(volume_number)}. " if volume_number&.nonzero?
    header += "Розділ #{Chapters::Formatting.format_decimal(number)}"
    header += " - #{title}" if title.present?
    header
  end

  def display_title_no_volume
    header = ''
    header += "Розділ #{Chapters::Formatting.format_decimal(number)}"
    header += " - #{title}" if title.present?
    header
  end

  delegate :description, :title, :slug, to: :fiction, prefix: true

  # Not yet visible to the general public (published_at is still in the future).
  def scheduled?
    published_at.present? && published_at > Time.current
  end

  # When the chapter went (or goes) live: schedule, draft→publish stamp, or created_at.
  def public_at
    published_at.presence || created_at
  end

  # Stored HTML. Rendering through Action Text in development wraps this in template comments.
  def content_html
    content&.body&.to_html.to_s
  end

  def slug_candidates = ["#{fiction&.title&.downcase}-rozdil-#{number}"]

  private

  def published_at_not_in_the_past
    return if published_at.blank?
    return if published_at >= PUBLISHED_AT_NOW_LEEWAY.ago
    return if persisted? && !published_at_changed?

    errors.add(:published_at, :in_the_past)
  end

  def cleanup_scanlator_ids
    self.scanlator_ids =
      if scanlator_ids.nil? && persisted? && scanlators.exists?
        scanlators.ids
      else
        scanlator_ids&.compact_blank
      end
  end

  def capture_scanlator_ids_for_stats_cache
    self.scanlator_ids_for_stats_cache = scanlator_ids
  end

  def invalidate_scanlator_stats_cache
    ids = scanlator_ids_for_stats_cache.presence || scanlator_ids
    Scanlators::StatsCacheInvalidation.for_scanlator_ids(ids)
  end
end
