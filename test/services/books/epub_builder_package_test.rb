# frozen_string_literal: true

require 'test_helper'
require 'zip'

module Books
  class EpubBuilderPackageTest < ActiveSupport::TestCase
    test 'package metadata names the whole fiction' do
      first, second = volume_pair
      path = build_epub([first, second], fiction_version_at: Time.zone.local(2026, 12, 16, 12))
      opf = zip_text(path, 'OEBPS/package.opf')

      assert_includes opf, first.fiction_title
      assert_includes opf, '<dc:language>uk</dc:language>'
      assert_includes opf, "fictions/#{first.fiction.slug}#epub-whole"
    ensure
      FileUtils.rm_f(path)
    end

    test 'nav nests volumes to volume pages' do
      first, second = volume_pair
      path = build_epub([first, second], fiction_version_at: Time.zone.local(2026, 12, 16, 12))
      nav = zip_text(path, 'OEBPS/nav.xhtml')

      assert_includes nav, 'Зміст'
      assert_match(%r{<a href="text/volume_1.xhtml">Том 1</a>\s*<ol>}m, nav)
      assert_match(%r{href="text/chapter_1.xhtml"}, nav)
    ensure
      FileUtils.rm_f(path)
    end

    test 'landmarks keep a single bodymatter and toc entry' do
      first, second = volume_pair
      path = build_epub([first, second], fiction_version_at: Time.zone.local(2026, 12, 16, 12))
      nav = zip_text(path, 'OEBPS/nav.xhtml')

      assert_equal 1, nav.scan('epub:type="bodymatter"').size
      assert_includes nav, 'epub:type="toc"'
      assert_includes nav, 'epub:type="colophon"'
    ensure
      FileUtils.rm_f(path)
    end

    test 'marks cover-image and keeps the bitmap off the spine' do
      path = epub_with_stubbed_cover
      opf = zip_text(path, 'OEBPS/package.opf')

      assert_includes opf, 'properties="cover-image"'
      assert_match(/itemref[^>]*linear="no"/, opf)
      assert_no_match(%r{itemref[^>]+images/cover}, opf)
    ensure
      FileUtils.rm_f(path)
    end

    test 'builds without a fiction cover image' do
      chapter = chapters(:one)
      rich_text_id = ActionText::RichText.find_by!(record: chapter, name: 'content').id
      path = write_epub(EpubBuilder.new([rich_text_id]).build)
      opf = zip_text(path, 'OEBPS/package.opf')

      assert_includes opf, '<dc:title>'
      assert_not_includes opf, 'properties="cover-image"'
      assert_not_includes opf, 'cover-image.xhtml'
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

    def volume_pair
      first = chapters(:one)
      second = chapters(:two)
      first.update!(volume_number: 1, scanlator_ids: first.scanlators.ids)
      second.update!(volume_number: 2, scanlator_ids: second.scanlators.ids)
      [first, second]
    end

    def build_epub(chapters, **)
      rich_text_ids = ActionText::RichText.where(record: chapters, name: 'content').pluck(:id)
      write_epub(EpubBuilder.new(rich_text_ids, nil, **).build)
    end

    def write_epub(book)
      path = Rails.root.join("tmp/epub_builder_package_#{SecureRandom.hex(4)}.epub").to_s
      book.generate_epub(path)
      path
    end

    def zip_text(path, entry)
      Zip::File.open(path) { |zip| zip.read(entry).force_encoding('UTF-8') }
    end
  end
end
