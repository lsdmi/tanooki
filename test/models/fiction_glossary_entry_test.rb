# frozen_string_literal: true

require 'test_helper'

class FictionGlossaryEntryTest < ActiveSupport::TestCase
  setup do
    @fiction = fictions(:one)
  end

  test 'requires source and canonical' do
    entry = FictionGlossaryEntry.new(fiction: @fiction)

    assert_not entry.valid?
    assert_predicate entry.errors[:source], :any?
    assert_predicate entry.errors[:canonical], :any?
  end

  test 'rejects duplicate source on the same fiction' do
    FictionGlossaryEntry.create!(fiction: @fiction, source: 'Anya', canonical: 'Аня')
    dup = FictionGlossaryEntry.new(fiction: @fiction, source: 'anya', canonical: 'Аня')

    assert_not dup.valid?
    assert_predicate dup.errors[:source], :any?
  end

  test 'matching finds by source canonical or note' do
    FictionGlossaryEntry.create!(fiction: @fiction, source: 'Bondarev', canonical: 'Бондарєв', note: 'капітан')

    assert_equal 1, @fiction.glossary_entries.matching('бондар').count
    assert_equal 1, @fiction.glossary_entries.matching('капітан').count
    assert_equal 0, @fiction.glossary_entries.matching('немає').count
  end

  test 'ordered sorts by source case-insensitively' do
    FictionGlossaryEntry.create!(fiction: @fiction, source: 'zeta', canonical: 'Зета')
    FictionGlossaryEntry.create!(fiction: @fiction, source: 'Mike', canonical: 'Микола')
    FictionGlossaryEntry.create!(fiction: @fiction, source: 'Anya', canonical: 'Аня')

    assert_equal %w[Anya Mike zeta], @fiction.glossary_entries.ordered.map(&:source)
  end
end
