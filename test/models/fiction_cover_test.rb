# frozen_string_literal: true

require 'test_helper'

class FictionCoverTest < ActiveSupport::TestCase
  setup do
    @fiction = fictions(:two)
    @user = users(:user_one)
    @scanlator = scanlators(:one)
  end

  test 'creating and destroying a cover touches fiction updated_at' do
    create_chapter_for(@fiction, volume_number: 1, number: 101)
    @fiction.update_column(:updated_at, 2.days.ago)
    cover = create_cover(@fiction, volume_number: 1)

    assert_operator @fiction.reload.updated_at, :>, 1.minute.ago

    @fiction.update_column(:updated_at, 2.days.ago)
    cover.destroy!

    assert_operator @fiction.reload.updated_at, :>, 1.minute.ago
  end

  test 'image is required and must be an allowed format' do
    assert_not @fiction.covers.new.valid?

    bad = @fiction.covers.new
    bad.image.attach(io: StringIO.new('not an image'), filename: 'bad.txt', content_type: 'text/plain')

    assert_not bad.valid?
    assert_not_empty bad.errors[:image]
  end

  test 'volume_number normalizes zero to nil and rejects negative or missing chapter volumes' do
    assert_nil create_cover(@fiction, volume_number: 0).volume_number
    assert_not build_cover(@fiction, volume_number: -1).valid?
    assert_not build_cover(@fiction, volume_number: 99).valid?
  end

  test 'volume_number is unique per fiction in model and database' do
    create_chapter_for(@fiction, volume_number: 2, number: 102)
    create_cover(@fiction, volume_number: 2)
    duplicate = build_cover(@fiction, volume_number: 2)

    assert_not duplicate.valid?
    assert_raises(ActiveRecord::RecordNotUnique) { duplicate.save!(validate: false) }
  end

  test 'multiple covers without volume_number and same volume on other fictions are allowed' do
    first = create_cover(@fiction, volume_number: nil, position: 0)
    second = create_cover(@fiction, volume_number: nil, position: 1)

    assert_equal [first.id, second.id], @fiction.covers.where(volume_number: nil).pluck(:id)

    create_chapter_for(@fiction, volume_number: 1, number: 103)
    create_chapter_for(fictions(:one), volume_number: 1, number: 104)
    create_cover(@fiction, volume_number: 1)

    assert_predicate create_cover(fictions(:one), volume_number: 1), :persisted?
  end

  test 'caption is normalized to nil when blank and capped at 80 chars' do
    assert_nil create_cover(@fiction, caption: '   ').caption
    assert_equal 'Арт до фіналу', create_cover(@fiction, caption: "  Арт  до\nфіналу  ").caption
    assert_not build_cover(@fiction, caption: 'а' * 81).valid?
  end

  test 'enforces limit of 8 standalone covers per fiction on create only; volume covers are not capped' do
    8.times { |idx| create_cover(@fiction, position: idx) }

    assert_not build_cover(@fiction, position: 8).valid?

    existing = @fiction.covers.where(volume_number: nil).first
    existing.caption = 'Оновлений підпис'

    assert_predicate existing, :valid?

    [1, 2, 3, 4, 5, 6, 7, 8, 9].each { |v| create_chapter_for(@fiction, volume_number: v, number: 200 + v) }
    9.times { |idx| create_cover(@fiction, volume_number: idx + 1) }

    assert_equal 9, @fiction.covers.where.not(volume_number: nil).count
  end

  test 'free volumes are chapter volumes without a cover, and volume 0 is not a volume' do
    create_chapter_for(@fiction, volume_number: 4, number: 310)
    create_chapter_for(@fiction, volume_number: 5, number: 311)
    create_cover(@fiction, volume_number: 4)
    @fiction.chapters.create!(title: 'Без тому', number: 312, volume_number: 0,
                              content: "<p>#{'Текст розділу. ' * 40}</p>", user: @user,
                              scanlator_ids: [@scanlator.id])

    assert_equal [5], FictionCover.free_volume_numbers(@fiction.reload).map(&:to_i)
  end

  test 'fiction covers are ordered by volume_number and destroyed with fiction' do
    [1, 2, 3].each { |v| create_chapter_for(@fiction, volume_number: v, number: 100 + v) }
    vol3 = create_cover(@fiction, volume_number: 3)
    vol1 = create_cover(@fiction, volume_number: 1)
    vol2 = create_cover(@fiction, volume_number: 2)

    assert_equal [vol1.id, vol2.id, vol3.id], @fiction.covers.reload.pluck(:id)
    assert_difference('FictionCover.count', -3) { @fiction.destroy! }
  end

  private

  def build_cover(fiction, **attrs)
    cover = fiction.covers.new(**attrs)
    cover.image.attach(
      io: File.open(file_fixture('cover_valid.webp')),
      filename: 'cover_valid.webp',
      content_type: 'image/webp'
    )
    cover
  end

  def create_cover(fiction, **attrs)
    build_cover(fiction, **attrs).tap(&:save!)
  end

  def create_chapter_for(fiction, volume_number:, number:)
    fiction.chapters.create!(
      title: "Розділ #{number}", number: number, volume_number: volume_number,
      content: "<p>#{'Текст розділу для перевірки тому. ' * 20}</p>",
      user: @user, scanlator_ids: [@scanlator.id]
    )
  end
end
