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

    test 'a whole-fiction cover is titled by the fiction and carries the version date' do
      args = capture_cover_args(fiction_version_at: Time.zone.local(2026, 9, 20, 12))

      assert_equal [chapters(:one).fiction_title, Date.new(2026, 9, 20)], args.values_at(:volume_title, :version_date)
    end

    test 'a section cover keeps the first chapter title and has no version date' do
      args = capture_cover_args

      assert_equal [EpubChapterHtml.title(chapters(:one)), nil], args.values_at(:volume_title, :version_date)
    end

    test 'a volume title still wins for a section cover' do
      assert_equal 'Том 1', capture_cover_args(volume_title: 'Том 1')[:volume_title]
    end

    test 'chapters_scope includes released chapters' do
      chapter = chapters(:one)
      rich_text = ActionText::RichText.find_by!(record: chapter, name: 'content')

      assert_includes EpubBuilder.chapters_scope([rich_text.id]), chapter
    end

    private

    def capture_cover_args(volume_title: nil, **)
      captured = {}
      generate = lambda { |_chapter, title = nil, **kwargs|
        captured.merge!(kwargs, volume_title: title)
        '<html></html>'
      }
      EpubCoverPage.stub(:generate, generate) do
        EpubBuilder.new([action_text_rich_texts(:rich_text_four).id], volume_title, **).build
      end
      captured
    end
  end
end
