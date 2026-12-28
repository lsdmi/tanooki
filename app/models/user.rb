# frozen_string_literal: true

# Registered site member (reader, author, or admin).
class User < ApplicationRecord
  include NormalizesWhitespace
  include UserProfile

  normalizes :email, with: ->(email) { email.strip.downcase }
  normalizes_squished :name

  devise :database_authenticatable, :registerable,
         :recoverable, :validatable, :confirmable

  devise :omniauthable, omniauth_providers: [:google_oauth2]

  validates :name, presence: true, uniqueness: true, length: { minimum: 3, maximum: 20 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }

  belongs_to :avatar
  belongs_to :latest_read_comment, class_name: 'Comment', inverse_of: :users, optional: true
  belongs_to :latest_read_paragraph_report, class_name: 'ParagraphReport', optional: true,
                                            inverse_of: :readers_who_last_saw
  has_many :comments, dependent: :destroy
  has_many :feature_requests, dependent: :destroy
  has_many :audiobook_requests, dependent: :destroy
  has_many :audiobook_entitlements, dependent: :destroy
  has_many :buymeacoffee_events, dependent: :nullify
  has_many :site_credit_ledger_entries, dependent: :delete_all

  has_many :epub_export_requests, dependent: :destroy
  has_many :publications, dependent: :destroy
  has_many :readings, class_name: 'ReadingProgress', dependent: :destroy
  has_many :notifications, dependent: :delete_all
  has_many :notification_mutes, dependent: :delete_all
  has_one :telegram_link, dependent: :delete
  has_many :chat_messages, dependent: :destroy
  has_many :fiction_ratings, dependent: :destroy
  has_many :fiction_reviews, dependent: :destroy

  has_one :trainer_profile, dependent: :delete
  has_many :user_pokemons, dependent: :destroy
  has_many :pokemons, through: :user_pokemons
  has_many :pokemon_encounters, dependent: :delete_all
  has_many :trainer_daily_quests, dependent: :delete_all
  has_many :trainer_items, dependent: :delete_all
  has_many :candy_transactions, dependent: :delete_all
  has_many :season_results, dependent: :delete_all
  has_many :pokemon_raid_attacks, class_name: 'PokemonRaidAttack', dependent: :delete_all
  has_many :pokemon_raid_badges, dependent: :delete_all

  has_many :api_tokens, dependent: :destroy
  has_many :scanlator_users, dependent: :destroy
  has_many :scanlators, through: :scanlator_users
  has_many :chapters, through: :scanlators
  has_many :fictions, through: :scanlators
  has_many :bookshelves, dependent: :destroy
  has_many :chapter_thanks, dependent: :destroy
  has_many :paragraph_reports, dependent: :destroy
  has_many :resolved_paragraph_reports, class_name: 'ParagraphReport', foreign_key: :resolved_by_id,
                                        inverse_of: :resolved_by, dependent: :nullify
  has_one :content_filter, class_name: 'UserContentFilter', dependent: :destroy
  has_many :hidden_packages, class_name: 'UserHiddenPackage', dependent: :destroy, inverse_of: :user
  has_many :submitted_contest_entries, class_name: 'ContestEntry', foreign_key: :submitter_id,
                                       inverse_of: :submitter, dependent: :nullify
  has_many :contest_entry_authors, dependent: :destroy
  has_many :contest_jurors, dependent: :destroy

  scope :avatarless, -> { where(avatar_id: nil) }

  after_create :trainer_profile

  def send_devise_notification(notification, *)
    devise_mailer.send(notification, self, *).deliver_later
  end

  def self.from_omniauth(access_token)
    data = access_token.info
    user = User.where(email: data[:email]).first

    user || User.create(
      avatar_id: Avatar.all.sample.id,
      confirmed_at: Time.zone.now,
      email: data[:email],
      name: data[:name][0, 20],
      password: Devise.friendly_token[0, 20]
    )
  end

  # Created on first use when missing (accounts made while the backfill deployed); the unique index settles a race.
  def trainer_profile
    super || (self.trainer_profile = TrainerProfile.create_or_find_by!(user: self))
  end

  def latest_battle
    PokemonBattle.involving(self)
                 .includes(:winner, :attacker, :defender)
                 .order(created_at: :desc, id: :desc).first
  end

  def manages_chapter?(chapter)
    admin? || chapters.exists?(id: chapter.id)
  end

  def manages_fiction?(fiction)
    admin? || fictions.exists?(id: fiction.id)
  end

  def adult_content_acknowledged?
    adult_content_acknowledged_at.present?
  end

  def sqid
    Sqids.new.encode([id])
  end

  def chat_avatar_url
    return unless avatar&.image&.attached?

    avatar.image.url
  end
end
