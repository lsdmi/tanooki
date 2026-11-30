# frozen_string_literal: true

require 'test_helper'

module Books
  class PrebuildFictionEpubsJobTest < ActiveSupport::TestCase
    test 'runs on the default queue, the builds themselves go to the heavy one' do
      assert_equal "#{Rails.env}_default", PrebuildFictionEpubsJob.new.queue_name
    end

    test 'perform runs the prebuilder' do
      called = false
      result = FictionEpubPrebuilder::Result.new(built: [], skipped: nil)
      FictionEpubPrebuilder.stub(:call, lambda {
        called = true
        result
      }) do
        PrebuildFictionEpubsJob.perform_now
      end

      assert called
    end
  end
end
