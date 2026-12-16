# frozen_string_literal: true

require 'test_helper'

module Fictions
  class IndexVariablesManagerTest < ActiveSupport::TestCase
    test 'hot_updates_counts returns fiction_id counts hash' do
      counts = IndexVariablesManager.hot_updates_counts

      assert_kind_of Hash, counts
      counts.each_value { |v| assert_kind_of Integer, v }
    end

    test 'most_reads returns unloaded relation' do
      with_memory_cache do
        result = IndexVariablesManager.most_reads

        assert_kind_of ActiveRecord::Relation, result
        assert_not_predicate result, :loaded?
      end
    end

    test 'most_reads preserves cached id order' do
      with_memory_cache do
        fiction = fictions(:one)
        fiction.scanlator_ids = fiction.scanlators.ids
        fiction.update!(chapter_count: 3, last_chapter_at: 1.day.ago, completed_at: nil, paused_at: nil)
        Rails.cache.write(IndexVariablesManager.most_reads_ids_cache_key, [fiction.id], expires_in: 1.hour)

        result = IndexVariablesManager.most_reads
        ids = IndexVariablesManager.send(:cached_most_reads_ids)

        assert_predicate ids, :any?
        assert_equal ids.first(10), result.limit(10).ids
      end
    end

    test 'popular_novelty returns unloaded relation' do
      with_memory_cache do
        result = IndexVariablesManager.popular_novelty

        assert_kind_of ActiveRecord::Relation, result
        assert_not_predicate result, :loaded?
      end
    end

    test 'popular_novelty preserves cached id order' do
      with_memory_cache do
        result = IndexVariablesManager.popular_novelty
        ids = IndexVariablesManager.send(:cached_popular_novelty_ids)

        cards = IndexVariablesManager::POPULAR_NOVELTY_INDEX_CARDS

        assert_equal ids.first(cards), result.ids if ids.any?
      end
    end

    test 'originals are ordered by their latest released chapter' do
      with_memory_cache do
        genre = genres(:original)
        older = fictions(:one)
        newer = fictions(:two)
        [older, newer].each { |fiction| fiction.genres << genre unless fiction.genres.exists?(genre.id) }

        assert_equal [newer.id, older.id], IndexVariablesManager.originals.ids
      end
    end

    test 'fanfictions are ordered by their latest released chapter' do
      with_memory_cache do
        genre = genres(:fanfiction)
        older = fictions(:one)
        newer = fictions(:two)
        [older, newer].each { |fiction| fiction.genres << genre unless fiction.genres.exists?(genre.id) }

        assert_equal [newer.id, older.id], IndexVariablesManager.fanfictions.ids
      end
    end

    test 'hot_updates returns unloaded relation' do
      result = IndexVariablesManager.hot_updates

      assert_kind_of ActiveRecord::Relation, result
      assert_not_predicate result, :loaded?
    end

    test 'hot_updates preserves cached id order' do
      result = IndexVariablesManager.hot_updates
      ids = IndexHotUpdates.send(:cached_ids)

      assert_equal ids.first(10), result.limit(10).ids if ids.any?
    end

    private

    def with_memory_cache
      original_cache = Rails.cache
      Rails.cache = ActiveSupport::Cache.lookup_store(:memory_store)
      Rails.cache.clear
      yield
    ensure
      Rails.cache = original_cache
    end
  end
end
