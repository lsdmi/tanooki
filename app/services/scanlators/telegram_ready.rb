# frozen_string_literal: true

require 'telegram/bot'

module Scanlators
  # Marks a team ready only when the handle is a public @username and @BakaInUaBot can post there.
  # Becoming ready stamps already-live chapters so the next release is the first Telegram post.
  class TelegramReady
    def self.call(scanlator)
      new(scanlator).call
    end

    def self.refresh_waiting
      Scanlator.awaiting_telegram_bot.find_each do |scanlator|
        break if call(scanlator) == :retry_later
      end
      Scanlator.where.not(telegram_ready_at: nil).find_each do |scanlator|
        disconnect(scanlator) if scanlator.telegram_username.blank?
      end
    end

    def self.disconnect(scanlator)
      StampExistingReleases.call(scanlator)
      scanlator.update_column(:telegram_ready_at, nil)
    end

    def initialize(scanlator)
      @scanlator = scanlator
    end

    def call
      return disconnect_if_ready if scanlator.telegram_username.blank?
      return if skip_check?

      become_ready if bot_can_post?
    rescue Telegram::Bot::Exceptions::ResponseError => e
      handle_response_error(e)
    rescue Faraday::Error, Timeout::Error, SocketError, SystemCallError => e
      retry_later(e)
    end

    private

    attr_reader :scanlator

    def skip_check?
      ENV['TELEGRAM_KEY'].blank? || scanlator.telegram_ready?
    end

    def handle_response_error(error)
      return retry_later(error) if rate_limited?(error)
      raise error unless unavailable_chat?(error)

      disconnect_if_ready
    end

    def unavailable_chat?(error)
      TelegramDigests.channel_unavailable?(error) || error.error_code.to_i == 400
    end

    # A blip talking to Telegram is not a team problem: leave them waiting and try on the next detector run.
    def retry_later(error)
      Rails.logger.warn("[Scanlators::TelegramReady] scanlator=#{scanlator.id} #{error.class}: #{error.message}")
      :retry_later
    end

    def rate_limited?(error)
      error.error_code.to_i == 429
    end

    def become_ready
      StampExistingReleases.call(scanlator)
      scanlator.update_column(:telegram_ready_at, Time.current)
    end

    def disconnect_if_ready
      self.class.disconnect(scanlator) if scanlator.telegram_ready_at.present?
    end

    def bot_can_post?
      member = TelegramBot.client.api.get_chat_member(chat_id: "@#{scanlator.telegram_username}", user_id: bot_id)
      posting_member?(member)
    end

    def posting_member?(member)
      return true if member.status == 'creator'
      return false unless member.status == 'administrator'

      member.can_post_messages
    end

    def bot_id
      Rails.cache.fetch('telegram_digests/bot_id', expires_in: 12.hours) do
        TelegramBot.client.api.get_me.id
      end
    end
  end
end
