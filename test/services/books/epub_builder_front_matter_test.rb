# frozen_string_literal: true

require 'test_helper'
require 'zip'

module Books
  class EpubBuilderFrontMatterTest < ActiveSupport::TestCase
    test 'splits image cover page from text titlepage' do
      path = epub_with_stubbed_cover
      titlepage = zip_text(path, 'OEBPS/text/cover.xhtml')
      image_page = zip_text(path, 'OEBPS/text/cover-image.xhtml')

      assert_includes image_page, 'class="epub-cover-image"'
      assert_not_includes titlepage, '<img'
      assert_includes titlepage, 'Джерело на Баці'
    ensure
      FileUtils.rm_f(path)
    end

    test 'title page omits version and legal copy' do
      path = epub_with_stubbed_cover
      titlepage = zip_text(path, 'OEBPS/text/cover.xhtml')

      assert_not_includes titlepage, 'Версія від'
      assert_not_includes titlepage, 'class="legal"'
    ensure
      FileUtils.rm_f(path)
    end

    test 'adds html contents after the title page' do
      path = build_volume_epub
      contents = zip_text(path, 'OEBPS/text/contents.xhtml')

      assert_includes contents, 'Зміст'
      assert_includes contents, 'class="contents-nav"'
      assert_includes contents, 'href="volume_1.xhtml"'
    ensure
      FileUtils.rm_f(path)
    end

    test 'inserts volume break pages for nested volumes' do
      path = build_volume_epub
      volume = zip_text(path, 'OEBPS/text/volume_1.xhtml')

      assert_includes volume, 'Том 1'
      assert_includes volume, 'epub-volume'
    ensure
      FileUtils.rm_f(path)
    end

    test 'colophon carries version date and legal notice' do
      path = build_volume_epub
      colophon = zip_text(path, 'OEBPS/text/colophon.xhtml')

      assert_includes colophon, 'Про цей файл'
      assert_includes colophon, 'Версія від 16 грудня 2026'
      assert_includes colophon, 'зв\'яжіться з нами'
    ensure
      FileUtils.rm_f(path)
    end

    test 'colophon links back to the fiction' do
      path = build_volume_epub
      colophon = zip_text(path, 'OEBPS/text/colophon.xhtml')

      assert_includes colophon, 'Джерело на Баці'
      assert_includes colophon, '/fictions/'
    ensure
      FileUtils.rm_f(path)
    end

    private

    def epub_with_stubbed_cover
      chapter = chapters(:one)
      rich_text_id = ActionText::RichText.find_by!(record: chapter, name: 'content').id
      jpeg = StringIO.new("\xFF\xD8\xFF\xD9".b)

      EpubDataUriImageOptimizer.stub(:optimize_attachment, ->(*) { [jpeg.string, 'jpg'] }) do
        write_epub(EpubBuilder.new([rich_text_id]).build)
      end
    end

    def build_volume_epub
      first = chapters(:one)
      second = chapters(:two)
      first.update!(volume_number: 1, scanlator_ids: first.scanlators.ids)
      second.update!(volume_number: 2, scanlator_ids: second.scanlators.ids)
      ids = ActionText::RichText.where(record: [first, second], name: 'content').pluck(:id)
      write_epub(EpubBuilder.new(ids, nil, fiction_version_at: Time.zone.local(2026, 12, 16, 12)).build)
    end

    def write_epub(book)
      path = Rails.root.join("tmp/epub_builder_front_#{SecureRandom.hex(4)}.epub").to_s
      book.generate_epub(path)
      path
    end

    def zip_text(path, entry)
      Zip::File.open(path) { |zip| zip.read(entry).force_encoding('UTF-8') }
    end
  end
end
