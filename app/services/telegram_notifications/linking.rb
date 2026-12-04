# frozen_string_literal: true

module TelegramNotifications
  # The life of a TelegramLink. The site issues a one-time token (shown only inside the t.me deep link, kept as a
  # digest); the bot confirms it with the chat that sent /start; /stop, a block, or a 403 revokes it.
  class Linking
    TOKEN_TTL = 15.minutes

    Result = Data.define(:status, :link)

    class << self
      # Starts (or restarts) pending linking for the user and returns the raw token for the deep link.
      def issue(user)
        token = SecureRandom.urlsafe_base64(24)
        link = TelegramLink.find_or_initialize_by(user_id: user.id)
        link.update!(chat_id: nil, linked_at: nil, revoked_at: nil, token_digest: digest(token),
                     token_expires_at: TOKEN_TTL.from_now)
        token
      end

      # :linked, :invalid (unknown, expired or already used) or :chat_taken (the chat belongs to another account).
      def confirm(token:, chat_id:)
        return Result.new(:invalid, nil) if token.blank?

        TelegramLink.transaction do
          link = TelegramLink.lock.find_by(token_digest: digest(token))
          next Result.new(:invalid, nil) unless pending?(link)
          next Result.new(:chat_taken, link) if chat_taken?(link, chat_id)

          Result.new(:linked, activate(link, chat_id))
        end
      end

      def revoke(link)
        link.update!(revoked_at: Time.current, chat_id: nil, token_digest: nil, token_expires_at: nil)
        link
      end

      def revoke_chat(chat_id)
        link = TelegramLink.find_by(chat_id:)
        link && revoke(link)
      end

      private

      def digest(token)
        Digest::SHA256.hexdigest(token.to_s)
      end

      def pending?(link)
        link.present? && link.chat_id.nil? && link.token_expires_at&.future?
      end

      def chat_taken?(link, chat_id)
        TelegramLink.where(chat_id:).where.not(id: link.id).exists?
      end

      # last_notification_id starts at the newest notification so the first digest is not the whole backlog.
      def activate(link, chat_id)
        link.update!(chat_id:, linked_at: Time.current, revoked_at: nil, token_digest: nil, token_expires_at: nil,
                     last_notification_id: Notification.where(user_id: link.user_id).maximum(:id).to_i)
        link
      end
    end
  end
end
