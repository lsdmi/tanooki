# frozen_string_literal: true

require 'test_helper'

class AiTranslationHiddenCountTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    @reader = users(:user_two)
    @reader.update!(hide_ai_translations: true)
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    sign_in @reader
  end

  test 'home counts an AI-only work in the hidden notice' do
    Rails.cache.write('hot_updates_ids', [@fiction.id, fictions(:two).id])
    Rails.cache.write(Fictions::IndexVariablesManager::LATEST_UPDATES_IDS_CACHE_KEY, [@fiction.id, fictions(:two).id])

    Search::TagCounts.stub(:call, {}) { get root_path }

    assert_select '[aria-label="Популярне ранобе"] a', text: @fiction.title, count: 0
    assert_includes response.body, I18n.t('content_filters.hidden_count', count: 1)
  ensure
    Rails.cache.delete('hot_updates_ids')
    Rails.cache.delete(Fictions::IndexVariablesManager::LATEST_UPDATES_IDS_CACHE_KEY)
  end

  test 'another reader shelf counts an AI-only work as hidden' do
    get bookshelf_url(bookshelves(:one).sqid)

    assert_select '#fiction-list-page a[href=?]', fiction_path(@fiction), count: 0
    assert_includes response.body, I18n.t('content_filters.hidden_count', count: 1)
  end

  test 'the all-updates calendar counts an AI-only release as hidden' do
    fiction_scanlators(:one).update!(ai_assist: nil)
    fiction_scanlators(:two).update!(ai_assist: 'assisted')

    get calendar_fictions_path

    assert_select '.event-card a', text: /\A#{Regexp.escape(fictions(:two).title)}\z/, count: 0
    assert_includes response.body, I18n.t('content_filters.hidden_count', count: 1)
  end
end
