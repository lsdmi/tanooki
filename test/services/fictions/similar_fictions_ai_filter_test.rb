# frozen_string_literal: true

require 'test_helper'

module Fictions
  class SimilarFictionsAiFilterTest < ActiveSupport::TestCase
    test 'hiding AI translations drops an AI-only match and counts it' do
      team = scanlators(:one)
      rare = genres(:three)
      base = listed('base-ai', genres: [rare], team:)
      assisted = listed('assisted-ai', genres: [rare], team: scanlators(:two))
      plain = listed('plain-ai', genres: [rare])
      FictionScanlator.find_by!(fiction: assisted, scanlator: scanlators(:two)).update!(ai_assist: 'assisted')
      filter = ContentFilters::Preference.new(hide_ai_translations: true)
      Rails.cache.write("similar-to/v5/#{base.id}", [plain.id, assisted.id])
      finder = SimilarFictions.new(base, filter:)
      ids = finder.fictions.map(&:id)

      assert_includes ids, plain.id
      assert_not_includes ids, assisted.id
      assert_equal 1, finder.hidden_count
    end

    private

    def listed(slug, genres: [], team: nil)
      fiction = Fiction.new(slug:, title: slug, author: 'Author', description: 'd' * 30, chapter_count: 1)
      fiction.save!(validate: false)
      genres.each { |genre| FictionGenre.create!(fiction:, genre:) }
      FictionScanlator.create!(fiction:, scanlator: team) if team
      fiction
    end
  end
end
