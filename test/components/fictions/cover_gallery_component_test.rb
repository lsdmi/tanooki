# frozen_string_literal: true

require 'test_helper'

module Fictions
  class CoverGalleryComponentTest < ViewComponentTestCase
    setup do
      @fiction = fictions(:one)
      @fiction.cover.attach(io: file_fixture('cover_valid.webp').open, filename: 'main.webp',
                            content_type: 'image/webp')
    end

    test 'renders a plain portrait without dots or region when there are no extra covers' do
      render_inline(CoverGalleryComponent.new(fiction: @fiction))

      assert_selector '.book-object-cover img[loading="eager"][fetchpriority="high"]'
      assert_no_selector '[role="region"]'
      assert_no_selector '[data-cover-gallery-target="dot"]'
    end

    test 'renders first slide eager and extra slides lazy inside carousel region' do
      attach_extra(caption: 'Арт першого тому')

      render_inline(CoverGalleryComponent.new(fiction: @fiction))

      assert_selector '[role="region"][aria-label="Обкладинки"][data-controller="cover-gallery"]'
      eager_slide = '[data-cover-gallery-target="slide"][aria-hidden="false"]'

      assert_selector "#{eager_slide} img[loading=\"eager\"][fetchpriority=\"high\"]"
      assert_selector '[data-cover-gallery-target="slide"][aria-hidden="true"] img[loading="lazy"]'
    end

    test 'renders dots, desktop arrows and lightbox dialog' do
      attach_extra

      render_inline(CoverGalleryComponent.new(fiction: @fiction))

      assert_selector 'button[aria-label="Обкладинка 1 з 2"][aria-current="true"]'
      assert_selector 'button[aria-label="Попередня обкладинка"]'
      assert_selector 'dialog[data-cover-gallery-target="lightbox"]', visible: :all
    end

    test 'does not render caption text in the gallery' do
      attach_extra(caption: 'Арт першого тому')

      render_inline(CoverGalleryComponent.new(fiction: @fiction))

      assert_no_text 'Арт першого тому'
      assert_no_selector '[data-caption]'
    end

    test 'omits the age badge from the cover frame' do
      @fiction.update!(content_rating: :eighteen)
      attach_extra

      render_inline(CoverGalleryComponent.new(fiction: @fiction))

      assert_no_selector '.book-object-cover span', text: '18+'
    end

    test 'hides a volume cover when its volume no longer has chapters' do
      chapter = Chapter.create!(fiction: @fiction, user: users(:user_one), title: 'Vol 9', number: 99,
                                volume_number: 9, content: 'x' * 500, scanlator_ids: [scanlators(:one).id])
      attach_extra(volume_number: 9, caption: 'Том 9')
      chapter.destroy!

      render_inline(CoverGalleryComponent.new(fiction: @fiction.reload))

      assert_no_selector '[role="region"]'
      assert_no_selector '[data-cover-gallery-target="dot"]'
    end

    private

    def attach_extra(volume_number: nil, caption: nil)
      cover = @fiction.covers.new(volume_number:, caption:)
      cover.image.attach(io: file_fixture('cover_valid.webp').open, filename: 'extra.webp', content_type: 'image/webp')
      cover.save!
      cover
    end
  end
end
