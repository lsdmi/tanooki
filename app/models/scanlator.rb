# frozen_string_literal: true

# Translation team (scanlator group) publishing fictions and chapters.
class Scanlator < ApplicationRecord
  include SoftDeletable
  include NormalizesWhitespace
  include ScanlatorLinks

  extend FriendlyId

  normalizes_squished :title, :description, :notice, :telegram_id
  normalizes :telegram_id, with: ->(value) { value.to_s.delete_prefix('@').presence }

  friendly_id :slug_candidates

  belongs_to :merged_into, class_name: 'Scanlator', optional: true, inverse_of: :merged_sources
  has_many :merged_sources, class_name: 'Scanlator', foreign_key: :merged_into_id, inverse_of: :merged_into,
                            dependent: :nullify

  has_one_attached :avatar, service: Rails.configuration.x.public_images.service
  has_one_attached :banner, service: Rails.configuration.x.public_images.service

  attr_accessor :member_ids

  before_validation :cleanup_member_ids
  before_destroy :check_associations

  has_many :chapter_scanlators, dependent: :destroy
  has_many :chapters, through: :chapter_scanlators

  has_many :fiction_scanlators, dependent: :destroy
  has_many :fictions, through: :fiction_scanlators

  has_many :scanlator_users, dependent: :destroy
  has_many :users, through: :scanlator_users
  has_many :scanlator_chapter_posts, dependent: :delete_all

  after_commit :sync_telegram_channel, on: %i[create update]

  validates :avatar, :banner, presence: true
  validates :description, length: { minimum: 3, maximum: 255 }, allow_blank: true
  validates :notice, length: { minimum: 3, maximum: 255 }, allow_blank: true
  validates :member_ids, presence: true
  validates :title, length: { minimum: 3, maximum: 100 }
  validates :telegram_id, length: { minimum: 3, maximum: 50 }, allow_blank: true
  validate :avatar_format, :banner_format

  # Public @username the channel bot can post to. Invite hashes and numeric ids stay on the profile link only.
  TELEGRAM_USERNAME = /\A[A-Za-z][A-Za-z0-9_]{4,31}\z/
  TELEGRAM_USERNAME_SQL = '^[A-Za-z][A-Za-z0-9_]{4,31}$'

  scope :with_telegram_channel, lambda {
    where("TRIM(LEADING '@' FROM TRIM(scanlators.telegram_id)) REGEXP ?", TELEGRAM_USERNAME_SQL)
  }
  scope :telegram_ready, -> { with_telegram_channel.where.not(telegram_ready_at: nil) }
  scope :awaiting_telegram_bot, -> { with_telegram_channel.where(telegram_ready_at: nil) }

  def telegram_username
    handle = telegram_id.to_s.strip.delete_prefix('@')
    handle if handle.match?(TELEGRAM_USERNAME)
  end

  def telegram_ready?
    telegram_ready_at.present? && telegram_username.present?
  end

  # Public profile: only fictions where this team still has a non-draft chapter.
  def fictions_with_published_chapters
    fictions.where(id: chapters.not_draft.select(:fiction_id))
  end

  def avatar_format
    return unless avatar.attached?
    return if avatar.content_type.in?(%w[image/jpeg image/png image/svg+xml image/webp])

    errors.add(:avatar, :invalid_format)
  end

  def banner_format
    return unless banner.attached?
    return if banner.content_type.in?(%w[image/jpeg image/png image/svg+xml image/webp])

    errors.add(:banner, :invalid_format)
  end

  def slug_candidates
    [
      title&.downcase
    ]
  end

  def active_recently?
    Stats.compute(self).active_recently?
  end

  def average_rating
    Stats.compute(self).average_rating
  end

  def total_rating_count
    Stats.compute(self).total_rating_count
  end

  private

  def check_associations
    return unless fictions.exists? || chapters.exists?

    errors.add(:base, 'Перш ніж видалити - приберіть всі пов\'язані з командою твори та розділи!')
    throw(:abort)
  end

  def sync_telegram_channel
    return unless saved_change_to_telegram_id?

    Scanlators::StampExistingReleases.call(self) if telegram_id.present?
    Scanlators::TelegramReady.call(self)
  end

  def cleanup_member_ids
    self.member_ids =
      if member_ids.nil? && persisted? && users.exists?
        users.ids
      else
        member_ids&.compact_blank
      end
  end
end
