# frozen_string_literal: true

# One broadcast campaign from the site (home strip). audience is reserved for v2 targeting; v1 is always all.
class SiteAnnouncement < ApplicationRecord
  TITLE_MAX = 80
  BODY_MAX = 160
  CTA_MAX = 40
  # "everyone" not "all" — ActiveRecord already defines `.all`.
  AUDIENCES = %w[everyone signed_in trainers].freeze
  KINDS = %w[news hit holiday awards].freeze

  has_many :site_announcement_dismissals, dependent: :delete_all

  validates :slug, :title, :cta_label, :cta_path, :starts_at, :ends_at, presence: true
  validates :slug, uniqueness: true, format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  validates :title, length: { maximum: TITLE_MAX }
  validates :body, length: { maximum: BODY_MAX }, allow_blank: true
  validates :cta_label, length: { maximum: CTA_MAX }
  # Relative site path only (`/awards/2026`); reject `//…` open redirects. `\z` for Brakeman ValidationRegex.
  validates :cta_path, format: { with: %r{\A/(?!/).*\z} }
  validates :priority, numericality: { only_integer: true }
  validates :audience, inclusion: { in: AUDIENCES }
  validates :kind, inclusion: { in: KINDS }
  validate :ends_after_starts

  scope :scheduled, lambda { |at = Time.current|
    where(starts_at: ..at, ends_at: at..).order(priority: :desc, starts_at: :desc)
  }

  def active?(at = Time.current)
    at.between?(starts_at, ends_at)
  end

  def schedule_state(at = Time.current)
    return :upcoming if at < starts_at
    return :past if at > ends_at

    :active
  end

  private

  def ends_after_starts
    return if starts_at.blank? || ends_at.blank? || ends_at > starts_at

    errors.add(:ends_at, 'має бути пізніше за початок')
  end
end
