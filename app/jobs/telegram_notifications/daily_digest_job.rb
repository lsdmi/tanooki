# frozen_string_literal: true

module TelegramNotifications
  # Daily (config/recurring.yml): one digest message per connected reader who has notifications on. Never retried as a
  # whole; each link moves past its digest only after Telegram accepted it, so a rerun repeats nothing.
  class DailyDigestJob < ApplicationJob
    queue_as :default

    # Telegram allows about 30 messages a second to different chats; stay well under it.
    SEND_INTERVAL = 0.04

    def perform
      return unless Bot.configured?

      counts = Hash.new(0)
      failures = []
      eligible.find_each { |link| deliver(link, counts, failures) }

      Rails.logger.info("[TelegramNotifications::DailyDigestJob] #{counts.to_h} failed=#{failures.size}")
      raise BatchErrors, "#{failures.size} digests failed: #{failures.first(5)}" if failures.any?
    end

    private

    # One failing reader must not hold back the rest; it is reported at the end of the run.
    def deliver(link, counts, failures)
      result = Deliver.call(link)
      counts[result] += 1
      sleep(SEND_INTERVAL) if result == :sent
    rescue StandardError => e
      failures << { link_id: link.id, error: e.message }
    end

    def eligible
      TelegramLink.active.joins(:user).where(users: { notifications_enabled: true }).includes(:user)
    end
  end
end
