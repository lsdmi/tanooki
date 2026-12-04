# frozen_string_literal: true

require 'test_helper'

module TelegramNotifications
  class DailyDigestJobTest < ActiveSupport::TestCase
    include NotificationReadersHelper
    include TelegramBotHelper

    setup do
      configure_bot
      @reader = users(:user_two)
      @link = active_link(@reader)
      create_notification(@reader, chapters(:one))
    end

    teardown { unconfigure_bot }

    test 'every connected reader gets one digest' do
      other = users(:user_one)
      active_link(other, chat_id: 4343)
      create_notification(other, chapters(:one))
      api = FakeApi.new

      run_job(api)

      assert_equal [4242, 4343], api.sent.pluck(:chat_id).sort
    end

    test 'a reader with notifications switched off gets nothing' do
      @reader.update_column(:notifications_enabled, false)
      api = FakeApi.new

      run_job(api)

      assert_empty api.sent
    end

    test 'a link that is only pending gets nothing' do
      @link.update!(chat_id: nil, token_digest: 'x')
      api = FakeApi.new

      run_job(api)

      assert_empty api.sent
    end

    test 'one failing reader does not stop the others and is reported' do
      other = users(:user_one)
      active_link(other, chat_id: 4343)
      create_notification(other, chapters(:one))
      api = FakeApi.new([telegram_error(500)])

      assert_raises(ApplicationJob::BatchErrors) { run_job(api) }
      assert_equal 1, api.sent.size
    end

    test 'a blocked bot revokes the link and the run still succeeds' do
      api = FakeApi.new([telegram_error(403)])

      run_job(api)

      assert_not_predicate @link.reload, :active?
    end

    test 'does nothing while the bot is not configured' do
      unconfigure_bot
      api = FakeApi.new

      run_job(api)

      assert_empty api.sent
    end

    private

    def run_job(api)
      job = DailyDigestJob.new
      job.define_singleton_method(:sleep) { |_seconds| nil }
      with_bot_api(api) { job.perform }
    end
  end
end
