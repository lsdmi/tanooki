# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubDataUriImagesTest < ActiveSupport::TestCase
    TINY_PNG = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=='
    TINY_PNG_BYTES = Base64.decode64(TINY_PNG)

    test 'extract replaces data uri src with epub image path and adds manifest item' do
      book = GEPUB::Book.new
      html = %(<p><img src="data:image/png;base64,#{TINY_PNG}"></p>)

      result = EpubDataUriImages.extract!(html, book: book, chapter_key: 'chapter_1')

      assert_includes result, '../images/chapter_1_0'
      assert manifest_item_for(book, 'chapter_1', 0)
    end

    test 'packages remote https images when the fetcher returns bytes' do
      book = GEPUB::Book.new
      html = %(<p><img src="https://example.test/a.png" alt="art"></p>)

      EpubRemoteImageFetcher.stub(:fetch, ->(*) { [TINY_PNG_BYTES, 'png'] }) do
        result = EpubDataUriImages.extract!(html, book: book, chapter_key: 'chapter_1')

        assert_includes result, '../images/chapter_1_0'
        assert_not_includes result, 'https://example.test/a.png'
      end
    end

    test 'replaces failed remote images with a placeholder link' do
      book = GEPUB::Book.new
      html = %(<p><img src="https://example.test/missing.png" alt="cover art"></p>)

      EpubRemoteImageFetcher.stub(:fetch, ->(*) { [nil, nil] }) do
        result = EpubDataUriImages.extract!(html, book: book, chapter_key: 'chapter_1')

        assert_includes result, 'epub-missing-image'
        assert_includes result, 'href="https://example.test/missing.png"'
        assert_not_includes result, '<img'
      end
    end

    test 'packages active storage redirect paths from chapter HTML' do
      book = GEPUB::Book.new
      blob = store_chapter_image
      redirect = "/rails/active_storage/blobs/redirect/#{blob.signed_id}/image.png"
      html = %(<p><img src="#{redirect}"></p>)

      result = EpubDataUriImages.extract!(html, book: book, chapter_key: 'chapter_1')

      assert_includes result, '../images/chapter_1_0'
      assert_not_includes result, '/rails/active_storage'
    end

    test 'removes empty image tags' do
      book = GEPUB::Book.new
      html = %(<p><img /><img src=""></p>)

      result = EpubDataUriImages.extract!(html, book: book, chapter_key: 'chapter_1')

      assert_equal '<p></p>', result
    end

    test 'embeds stored chapter images linked by URL' do
      book = GEPUB::Book.new
      blob = store_chapter_image
      html = %(<p><img src="#{Chapters::Images.url_for(blob)}"></p>)

      result = EpubDataUriImages.extract!(html, book: book, chapter_key: 'chapter_3')

      assert_includes result, '../images/chapter_3_0'
      assert_not_includes result, Chapters::Images.url_for(blob)
    end

    test 'extracts multiple inline images with stable indices' do
      book = GEPUB::Book.new
      html = <<~HTML
        <p><img src="data:image/png;base64,#{TINY_PNG}"></p>
        <p><img src="data:image/png;base64,#{TINY_PNG}"></p>
      HTML

      result = EpubDataUriImages.extract!(html, book: book, chapter_key: 'chapter_2')

      assert_includes result, '../images/chapter_2_0'
      assert_includes result, '../images/chapter_2_1'
      assert manifest_item_for(book, 'chapter_2', 0)
    end

    private

    def manifest_item_for(book, chapter_key, index)
      extension = Attachments::VariantProcessing.available? ? 'jpg' : 'png'
      href = "images/#{chapter_key}_#{index}.#{extension}"

      assert_not_nil book.manifest.item_by_href(href)
    end
  end
end
