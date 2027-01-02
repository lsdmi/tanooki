# frozen_string_literal: true

require 'test_helper'

class AiTranslationPersonalSurfacesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    @reader = users(:user_one)
    @reader.update!(hide_ai_translations: true)
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    sign_in @reader
  end

  test 'the library still lists an AI-only work' do
    get library_path(section: :active)

    assert_select 'a[href=?]', fiction_path(@fiction)
  end

  test 'the owner still sees an AI-only work on their shelf' do
    get bookshelf_url(bookshelves(:one).sqid)

    assert_select '#fiction-list-page a[href=?]', fiction_path(@fiction)
  end

  test 'library recommendations hide an AI-only work' do
    recommended = Fiction.new(title: 'AI Related', author: 'Author', description: 'd' * 30, slug: 'ai-related')
    recommended.save!(validate: false)
    FictionScanlator.create!(fiction: recommended, scanlator: scanlators(:two), ai_assist: 'assisted')
    Rails.cache.write("user:#{@reader.id}:related_fictions_v2:active", [recommended.id])

    get library_path(section: :active)

    assert_select 'a[href=?]', fiction_path(@fiction)
    assert_select 'a[href=?]', fiction_path(recommended), count: 0
  ensure
    Rails.cache.delete("user:#{@reader.id}:related_fictions_v2:active")
  end

  test 'calendar subscriptions keep an AI-only release' do
    fiction_scanlators(:two).update!(ai_assist: 'assisted')

    get calendar_fictions_path(subscriptions: true)

    assert_select '.event-card a', text: /\A#{Regexp.escape(fictions(:two).title)}\z/
  end
end
