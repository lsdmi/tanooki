# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubBuilderChaptersScopeTest < ActiveSupport::TestCase
    test 'chapters_scope excludes drafts' do
      chapter = chapters(:one)
      rich_text = ActionText::RichText.find_by!(record: chapter, name: 'content')
      chapter.update!(status: :draft, scanlator_ids: chapter.scanlators.ids)

      assert_not_includes EpubBuilder.chapters_scope([rich_text.id]), chapter
    end

    test 'a whole-fiction cover is titled by the fiction' do
      version_at = Time.zone.local(2026, 9, 20, 12)

      assert_equal chapters(:one).fiction_title, capture_cover_title(fiction_version_at: version_at)
    end

    test 'a section cover keeps the first chapter title' do
      assert_equal EpubChapterHtml.title(chapters(:one)), capture_cover_title
    end

    test 'a volume title still wins for a section cover' do
      assert_equal 'Том 1', capture_cover_title(volume_title: 'Том 1')
    end

    test 'whole-fiction version date is passed to the colophon' do
      captured = {}
      EpubCoverSpine.stub(:add_colophon!, lambda { |*_args, version_date:|
        captured[:version_date] = version_date
      }) do
        EpubBuilder.new(
          [action_text_rich_texts(:rich_text_four).id],
          nil,
          fiction_version_at: Time.zone.local(2026, 9, 20, 12)
        ).build
      end

      assert_equal Date.new(2026, 9, 20), captured[:version_date]
    end

    test 'chapters_scope includes released chapters' do
      chapter = chapters(:one)
      rich_text = ActionText::RichText.find_by!(record: chapter, name: 'content')

      assert_includes EpubBuilder.chapters_scope([rich_text.id]), chapter
    end

    private

    def capture_cover_title(volume_title: nil, **)
      captured = nil
      generate = lambda { |_chapter, title = nil|
        captured = title
        '<html></html>'
      }
      EpubCoverPage.stub(:generate, generate) do
        EpubBuilder.new([action_text_rich_texts(:rich_text_four).id], volume_title, **).build
      end
      captured
    end
  end
end
