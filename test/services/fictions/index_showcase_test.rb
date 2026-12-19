# frozen_string_literal: true

require 'test_helper'

module Fictions
  class IndexShowcaseTest < ActiveSupport::TestCase
    setup do
      Rails.cache.delete(IndexShowcase::CACHE_KEY)
      @fiction = prepare_showcase_fiction(fictions(:one))
    end

    test 'samples a fiction with a cover and a short description' do
      ids = with_pool { IndexShowcase.for_index.map(&:id) }

      assert_equal [@fiction.id], ids
    end

    test 'keeps a larger pool than the single visible slide' do
      assert_operator IndexShowcase::POOL_LIMIT, :>, 8
    end

    test 'loads a pool so the showcase can offer another work' do
      other = prepare_showcase_fiction(fictions(:two))
      ids = with_pool([@fiction.id, other.id]) { IndexShowcase.for_index.map(&:id) }

      assert_equal 2, ids.size
      picked = IndexShowcase.pick(IndexShowcase.for_index, 0)

      assert_equal 1, picked.size
      assert_includes ids, picked.first.id
    end

    test 'never samples a licensed work' do
      license!
      showcase = with_pool { IndexShowcase.for_index }

      assert_empty showcase
    end

    test 'drops a work licensed after its id was cached' do
      with_pool { IndexShowcase.for_index.load }
      license!
      showcase = with_pool { IndexShowcase.for_index }

      assert_empty showcase
    end

    test 'drops a work whose cover was removed after its id was cached' do
      with_pool { IndexShowcase.for_index.load }
      @fiction.cover.purge
      showcase = with_pool { IndexShowcase.for_index }

      assert_empty showcase
    end

    test 'still samples a work that has a cover and no banner' do
      @fiction.banner.purge
      ids = with_pool { IndexShowcase.for_index.map(&:id) }

      assert_equal [@fiction.id], ids
    end

    test 'never samples a stale unfinished work' do
      @fiction.update!(last_chapter_at: 91.days.ago, completed_at: nil)
      showcase = with_pool { IndexShowcase.for_index }

      assert_empty showcase
    end

    test 'still samples a finished work without recent chapters' do
      @fiction.update!(last_chapter_at: 200.days.ago, completed_at: Time.current, paused_at: nil)
      ids = with_pool { IndexShowcase.for_index.map(&:id) }

      assert_equal [@fiction.id], ids
    end

    test 'never samples a paused work' do
      @fiction.update!(paused_at: Time.current, last_chapter_at: 1.day.ago, completed_at: nil)
      showcase = with_pool { IndexShowcase.for_index }

      assert_empty showcase
    end

    private

    def prepare_showcase_fiction(fiction)
      fiction.scanlator_ids = fiction.scanlators.ids
      fiction.update!(
        short_description: 'Коротко про твір для слайда вітрини',
        chapter_count: 3,
        last_chapter_at: 1.day.ago,
        completed_at: nil,
        paused_at: nil
      )
      fiction.cover.attach(valid_cover_upload) unless fiction.cover.attached?
      fiction
    end

    def with_pool(ids = [@fiction.id], &)
      IndexVariablesManager.stub(:latest_updates_ids_for_badges, ids) do
        IndexVariablesManager.stub(:most_reads_ids_for_badges, []) do
          IndexVariablesManager.stub(:popular_novelty_ids_for_badges, [], &)
        end
      end
    end

    def license!
      @fiction.update!(licensed_at: 1.day.ago, license_publisher: 'Видавництво Тест')
    end
  end
end
