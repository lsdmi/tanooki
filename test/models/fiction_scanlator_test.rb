# frozen_string_literal: true

require 'test_helper'

class FictionScanlatorTest < ActiveSupport::TestCase
  test 'existing pairs stay unspecified' do
    pair = fiction_scanlators(:one)

    assert_nil pair.ai_assist
    assert_predicate pair, :valid?
  end

  test 'the same fiction and team cannot be linked twice' do
    duplicate = FictionScanlator.new(fiction: fictions(:one), scanlator: scanlators(:one))

    assert_raises(ActiveRecord::RecordNotUnique) { duplicate.save!(validate: false) }
  end

  test 'none and assisted are allowed' do
    pair = fiction_scanlators(:one)

    pair.ai_assist = 'none'

    assert_predicate pair, :valid?

    pair.ai_assist = 'assisted'

    assert_predicate pair, :valid?
  end

  test 'unknown ai_assist is rejected' do
    pair = fiction_scanlators(:one)
    pair.ai_assist = 'maybe'

    assert_not pair.valid?
  end

  test 'an original cannot be marked assisted' do
    fiction = fictions(:one)
    FictionGenre.create!(fiction:, genre: genres(:original))
    pair = fiction_scanlators(:one)
    pair.ai_assist = 'assisted'

    assert_not pair.valid?
  end
end
