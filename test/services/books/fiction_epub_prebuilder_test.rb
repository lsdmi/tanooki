# frozen_string_literal: true

require 'test_helper'

module Books
  class FictionEpubPrebuilderTest < ActiveSupport::TestCase
    FakeMemory = Struct.new(:rss_mb)

    setup do
      @fiction = fictions(:one)
      @fiction.update_columns(completed_at: 1.day.ago, views: 500)
      Library::RequestMemo.reset
    end

    test 'queues a shared build for an eligible finished fiction without a file' do
      result = nil

      assert_difference('EpubExportRequest.shared.count') { result = prebuild }

      assert_equal [@fiction.id], result.built
    end

    test 'spaces the builds out on the heavy queue' do
      make_second_fiction_eligible
      waits = []
      scheduler = Object.new
      scheduler.define_singleton_method(:perform_later) { |*| nil }

      Books::GenerateEpubJob.stub(:set, ->(wait:) { (waits << wait) && scheduler }) do
        FictionEpubPrebuilder.call(memory: FakeMemory.new(400))
      end

      assert_equal [0.seconds, FictionEpubPrebuilder::SPACING], waits
    end

    test 'does not rebuild a fiction whose file is current' do
      prebuild

      assert_no_difference('EpubExportRequest.count') { assert_empty prebuild.built }
    end

    test 'skips fictions that are not eligible' do
      scanlators(:one).update_columns(convertable: false)

      assert_no_difference('EpubExportRequest.count') { assert_empty prebuild.built }
    end

    test 'skips an unfinished fiction' do
      @fiction.update_columns(completed_at: nil)

      assert_empty prebuild.built
    end

    test 'stops at the nightly cap, most read first' do
      make_second_fiction_eligible

      result = prebuild(max_builds: 1)

      assert_equal [fictions(:two).id], result.built
    end

    test 'does nothing while the worker memory is high' do
      result = nil

      assert_no_difference('EpubExportRequest.count') do
        result = prebuild(memory: FakeMemory.new(FictionEpubPrebuilder::MAX_START_RSS_MB))
      end

      assert_equal :memory, result.skipped
    end

    test 'runs where memory cannot be read' do
      assert_equal [@fiction.id], prebuild(memory: FakeMemory.new(nil)).built
    end

    test 'does nothing while the kill switch is on' do
      ENV[FictionEpubEligibility::KILL_SWITCH_ENV] = 'true'

      assert_equal :disabled, prebuild.skipped
    ensure
      ENV.delete(FictionEpubEligibility::KILL_SWITCH_ENV)
    end

    private

    def make_second_fiction_eligible
      fictions(:two).update_columns(completed_at: 1.day.ago, views: 900)
      ActionText::RichText.create!(record: chapters(:three), name: 'content', body: 'text')
    end

    def prebuild(max_builds: FictionEpubPrebuilder::MAX_BUILDS, memory: FakeMemory.new(400))
      Books::GenerateEpubJob.stub(:perform_later, ->(*) {}) do
        FictionEpubPrebuilder.call(max_builds:, memory:)
      end
    end
  end
end
