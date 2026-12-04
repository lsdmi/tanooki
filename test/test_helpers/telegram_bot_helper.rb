# frozen_string_literal: true

# A configured notification bot and a recording stand-in for its API, so no test talks to Telegram.
module TelegramBotHelper
  SECRET = 'webhook-secret-for-tests'

  # The bot's real credentials live in config/credentials.yml.enc and are readable in tests wherever master.key is.
  # Tests must not depend on them, so the bot reads its settings from the TELEGRAM_NOTIFY_* variables alone.
  module EnvOnlySettings
    private

    def setting(_key, env_name)
      ENV[env_name].presence
    end
  end
  TelegramNotifications::Bot.singleton_class.prepend(EnvOnlySettings)

  # Telegram answers errors with a JSON body that carries the code.
  def telegram_error(code, **extra)
    body = { ok: false, error_code: code, description: 'test' }.merge(extra).to_json
    Telegram::Bot::Exceptions::ResponseError.new(response: Struct.new(:body, :status).new(body, code))
  end

  # Records send_message calls; `failures` are raised, oldest first, before anything is recorded again.
  class FakeApi
    attr_reader :sent

    def initialize(failures = [])
      @sent = []
      @failures = failures
    end

    def send_message(**params)
      failure = @failures.shift
      raise failure if failure

      @sent << params
    end
  end

  def configure_bot
    ENV['TELEGRAM_NOTIFY_BOT_TOKEN'] = 'test-token'
    ENV['TELEGRAM_NOTIFY_BOT_USERNAME'] = 'baka_test_bot'
    ENV['TELEGRAM_NOTIFY_WEBHOOK_SECRET'] = SECRET
  end

  def unconfigure_bot
    %w[TELEGRAM_NOTIFY_BOT_TOKEN TELEGRAM_NOTIFY_BOT_USERNAME TELEGRAM_NOTIFY_WEBHOOK_SECRET]
      .each { |name| ENV.delete(name) }
  end

  def with_bot_api(api, &)
    TelegramNotifications::Bot.stub(:client, Struct.new(:api).new(api), &)
  end

  def active_link(user, chat_id: 4242, last_notification_id: 0)
    TelegramLink.create!(user:, chat_id:, linked_at: Time.current, last_notification_id:)
  end
end
