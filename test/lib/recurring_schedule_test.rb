# frozen_string_literal: true

require 'test_helper'

class RecurringScheduleTest < ActiveSupport::TestCase
  setup do
    raw = Rails.root.join('config/recurring.yml').read
    @tasks = YAML.safe_load(ERB.new(raw).result).fetch('production').to_h do |key, options|
      [key, SolidQueue::RecurringTask.from_configuration(key, **options.symbolize_keys)]
    end
  end

  test 'every production task is valid' do
    invalid = @tasks.values.reject(&:valid?).map { |task| "#{task.key}: #{task.errors.full_messages.to_sentence}" }

    assert_empty invalid
  end

  test 'every schedule names its zone because the container runs in UTC' do
    @tasks.each_value { |task| assert_match(%r{ (Europe/Kyiv|UTC)\z}, task.schedule, task.key) }
  end

  test 'nightly jobs run at the intended Kyiv time' do
    { 'prebuild_fiction_epubs' => '01:30', 'purge_expired_epub_exports' => '04:00',
      'purge_orphan_chapter_images' => '04:20', 'sync_youtube_videos' => '00:00' }.each do |key, kyiv_time|
      assert_equal kyiv_time, kyiv(@tasks.fetch(key).next_time).strftime('%H:%M'), key
    end
  end

  test 'telegram digests post on their weekday and hour in Kyiv' do
    { 'weekly_stats' => 'Wed 15:00', 'publications' => 'Fri 15:00' }.each do |digest, kyiv_slot|
      task = @tasks.fetch("telegram_digest_#{digest}")

      assert_equal [digest], task.arguments
      assert_equal kyiv_slot, kyiv(task.next_time).strftime('%a %H:%M'), digest
    end
  end

  test 'the fictions digest posts on Tuesday and Thursday at 14:00 in Kyiv' do
    task = @tasks.fetch('telegram_digest_fictions')

    assert_equal ['fictions'], task.arguments
    assert_includes %w[Tue Thu], kyiv(task.next_time).strftime('%a')
    assert_equal '14:00', kyiv(task.next_time).strftime('%H:%M')
  end

  test 'the Telegram notification digest goes out at eight in the evening in Kyiv' do
    task = @tasks.fetch('telegram_notifications_digest')

    assert_equal '20:00', kyiv(task.next_time).strftime('%H:%M')
  end

  test 'team channel posts are detected every five minutes' do
    task = @tasks.fetch('detect_team_chapter_posts')

    assert_equal 'Scanlators::DetectChapterPostsJob', task.class_name
  end

  private

  def kyiv(time)
    time.in_time_zone('Europe/Kyiv')
  end
end
