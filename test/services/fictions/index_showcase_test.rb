# frozen_string_literal: true

require 'test_helper'

module Fictions
  class IndexShowcaseTest < ActiveSupport::TestCase
    setup do
      Rails.cache.delete(IndexShowcase::CACHE_KEY)
      @fiction = fictions(:one)
      place_ready_hit(@fiction, position: 1)
    end

    test 'loads a current-season hit that has a banner and lettering' do
      ids = IndexShowcase.for_index.map(&:id)

      assert_equal [@fiction.id], ids
    end

    test 'pool stays within the season slot count' do
      assert_equal ShowcaseSeason::SLOT_COUNT, IndexShowcase::POOL_LIMIT
    end

    test 'keeps season order so the showcase can offer the next hit' do
      other = fictions(:two)
      place_ready_hit(other, position: 2)
      ids = IndexShowcase.for_index.map(&:id)

      assert_equal [@fiction.id, other.id], ids
      picked = IndexShowcase.pick(IndexShowcase.for_index, 1)

      assert_equal [other.id], picked.map(&:id)
    end

    test 'never loads a licensed season hit' do
      license!
      showcase = IndexShowcase.for_index

      assert_empty showcase
    end

    test 'drops a hit licensed after its id was cached' do
      IndexShowcase.for_index.load
      license!
      showcase = IndexShowcase.for_index

      assert_empty showcase
    end

    test 'drops a hit whose lettering was removed after its id was cached' do
      IndexShowcase.for_index.load
      @fiction.lettering.purge
      showcase = IndexShowcase.for_index

      assert_empty showcase
    end

    test 'skips a season hit without lettering' do
      @fiction.lettering.purge
      Rails.cache.delete(IndexShowcase::CACHE_KEY)

      assert_empty IndexShowcase.for_index
    end

    test 'skips a catalog work that is outside the season' do
      outsider = fictions(:two)
      outsider.banner.attach(showcase_banner_upload)
      outsider.lettering.attach(showcase_lettering_upload)
      ids = IndexShowcase.for_index.map(&:id)

      assert_equal [@fiction.id], ids
    end

    test 'drops a season hit hidden by the content filter' do
      filter = ContentFilters::Preference.new(hidden_genre_ids: [genres(:one).id])
      showcase = IndexShowcase.for_index(filter:)

      assert_empty showcase
    end

    test 'still loads a stale unfinished season hit' do
      @fiction.update!(last_chapter_at: 91.days.ago, completed_at: nil, paused_at: nil)
      ids = IndexShowcase.for_index.map(&:id)

      assert_equal [@fiction.id], ids
    end

    private

    def place_ready_hit(fiction, position:)
      season = ShowcaseSeason.current_season || ShowcaseSeason.create!(name: 'Q1 2027', current: true)
      season.entries.create!(fiction:, position:)
      attach_ready_kit(fiction)
      Rails.cache.delete(IndexShowcase::CACHE_KEY)
    end

    def attach_ready_kit(fiction)
      fiction.banner.attach(showcase_banner_upload) unless fiction.banner.attached?
      fiction.lettering.attach(showcase_lettering_upload) unless fiction.lettering.attached?
    end

    def license!
      @fiction.update!(licensed_at: 1.day.ago, license_publisher: 'Видавництво Тест')
    end
  end
end
