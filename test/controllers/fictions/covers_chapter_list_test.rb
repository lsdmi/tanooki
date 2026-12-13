# frozen_string_literal: true

require 'test_helper'

class FictionsCoversChapterListTest < ActionDispatch::IntegrationTest
  setup do
    ActionController::Base.cache_store.clear
    @fiction = fictions(:one)
    @editor = users(:user_one)
    add_chapter(volume_number: 1, number: 1)
    add_chapter(volume_number: 2, number: 2)
  end

  test 'a volume header shows its extra cover when the volume has listed chapters' do
    add_cover(volume_number: 1)

    get fiction_path(@fiction)

    assert_select "div.accordion[data-section-key='v-1.0'] .accordion-header img[alt='']", count: 1
    assert_select "div.accordion[data-section-key='v-2.0'] .accordion-header img", count: 0
  end

  test 'a cover whose volume has no chapters left adds no header' do
    chapter = add_chapter(volume_number: 9, number: 9)
    add_cover(volume_number: 9)
    chapter.destroy!

    get fiction_path(@fiction)

    assert_select "div.accordion[data-section-key='v-9.0']", count: 0
    assert_select '.accordion-header img', count: 0
  end

  private

  def add_chapter(volume_number:, number:)
    Chapter.create!(fiction: @fiction, user: @editor, title: "Розділ #{number}", number:, volume_number:,
                    content: "<p>#{'Текст розділу для перевірки обкладинки тому. ' * 20}</p>",
                    scanlator_ids: [scanlators(:one).id])
  end

  def add_cover(volume_number:)
    FictionCover.create!(fiction: @fiction, volume_number:, position: 0,
                         image: fixture_file_upload('cover_valid.webp', 'image/webp'))
  end
end
