# frozen_string_literal: true

require 'test_helper'

module Books
  class PurgeExpiredEpubExportsTest < ActiveSupport::TestCase
    test 'call removes expired epub export requests' do
      EpubExportRequest.create!(
        user: users(:user_one),
        rich_text_ids: [action_text_rich_texts(:rich_text_four).id],
        expires_at: 1.hour.ago
      )
      EpubExportRequest.create!(
        user: users(:user_one),
        rich_text_ids: [action_text_rich_texts(:rich_text_four).id],
        expires_at: 1.hour.from_now
      )

      result = nil
      assert_difference('EpubExportRequest.count', -1) do
        result = PurgeExpiredEpubExports.call
      end

      assert_equal 1, result.purged
      assert_empty result.errors
    end

    test 'call removes a shared file once a newer one is ready, after the grace period' do
      old = shared_export(status: :ready, created_at: 3.days.ago)
      current = shared_export(status: :ready, created_at: 2.days.ago)

      PurgeExpiredEpubExports.call

      assert_not EpubExportRequest.exists?(old.id)
      assert EpubExportRequest.exists?(current.id)
    end

    test 'call keeps a superseded shared file during the grace period' do
      old = shared_export(status: :ready, created_at: 3.hours.ago)
      shared_export(status: :ready, created_at: 1.hour.ago)

      assert_no_difference('EpubExportRequest.count') { PurgeExpiredEpubExports.call }
      assert EpubExportRequest.exists?(old.id)
    end

    test 'call keeps the only ready shared file of a fiction however old' do
      only = shared_export(status: :ready, created_at: 10.days.ago)

      PurgeExpiredEpubExports.call

      assert EpubExportRequest.exists?(only.id)
    end

    test 'call removes an old failed shared build and keeps a running one' do
      failed = shared_export(status: :failed, created_at: 3.days.ago)
      running = shared_export(status: :processing, created_at: 3.days.ago)

      PurgeExpiredEpubExports.call

      assert_not EpubExportRequest.exists?(failed.id)
      assert EpubExportRequest.exists?(running.id)
    end

    private

    def shared_export(status:, created_at:)
      EpubExportRequest.create!(
        fiction: fictions(:one), rich_text_ids: [3], content_fingerprint: SecureRandom.hex(8), status:, created_at:
      )
    end
  end
end
