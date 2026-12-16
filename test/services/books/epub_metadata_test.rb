# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubMetadataTest < ActiveSupport::TestCase
    test 'writes title language and publisher for a volume' do
      chapter = chapters(:one)
      book = GEPUB::Book.new

      EpubMetadata.apply!(book, chapters: [chapter], volume_title: 'Том 1')

      assert_equal 'Том 1', book.title.to_s
      assert_equal 'uk', book.language.to_s
      assert_equal EpubMetadata::PUBLISHER, book.publisher.to_s
    end

    test 'volume identifier includes a parameterized scope suffix' do
      chapter = chapters(:one)
      book = GEPUB::Book.new

      EpubMetadata.apply!(book, chapters: [chapter], volume_title: 'Том 1')

      assert_includes book.identifier.to_s, "fictions/#{chapter.fiction.slug}#epub-tom-1"
    end

    test 'adds author and translators' do
      chapter = chapters(:one)
      book = GEPUB::Book.new

      EpubMetadata.apply!(book, chapters: [chapter], volume_title: 'Том 1')

      assert_equal chapter.author, book.creator.to_s
      assert_includes book.contributor_list.map(&:to_s), 'One'
    end

    test 'whole-fiction title and identifier use the fiction slug' do
      chapter = chapters(:one)
      book = GEPUB::Book.new
      stamped = Time.zone.local(2026, 9, 20, 12)

      EpubMetadata.apply!(book, chapters: [chapter], fiction_version_at: stamped)

      assert_equal chapter.fiction_title, book.title.to_s
      assert_equal "https://baka.in.ua/fictions/#{chapter.fiction.slug}#epub-whole", book.identifier.to_s
      assert_equal stamped.utc.iso8601, book.date.to_s
    end
  end
end
