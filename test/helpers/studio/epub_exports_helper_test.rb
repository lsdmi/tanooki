# frozen_string_literal: true

require 'test_helper'

module Studio
  class EpubExportsHelperTest < ActionView::TestCase
    include EpubExportsHelper

    test 'heading prefers fiction title for shared whole-fiction exports' do
      fiction = fictions(:one)
      export = EpubExportRequest.new(fiction:, filename: 'ignored.epub', rich_text_ids: [1])

      assert_equal fiction.title, epub_export_heading(export)
      assert_equal 'Цілий твір', epub_export_kind_label(export)
    end

    test 'heading falls back to filename without extension' do
      export = EpubExportRequest.new(filename: 'My Book. Chapter.epub', rich_text_ids: [1], user: users(:user_one))

      assert_equal 'My Book. Chapter', epub_export_heading(export)
      assert_equal 'Розділ', epub_export_kind_label(export)
    end

    test 'preparing status uses a human step when present' do
      export = EpubExportRequest.new(
        status: :processing,
        processing_step: 'cover',
        rich_text_ids: [1],
        user: users(:user_one)
      )

      assert_equal 'Готується… титулка', epub_export_status_text(export)
    end
  end
end
