# frozen_string_literal: true

require 'test_helper'

module Fictions
  class ShowcaseHelperTest < ActionView::TestCase
    include ShowcaseHelper
    include Library::ChapterCatalogHelper
    include Rails.application.routes.url_helpers

    setup do
      @fiction = fictions(:one)
      @first = chapters(:one)
      @resume = chapters(:two)
    end

    test 'guest read href is the first chapter' do
      @viewer = nil

      assert_equal chapter_path(@first), showcase_read_href(@fiction)
      assert_equal 'Читати', showcase_read_label(@fiction)
    end

    test 'signed-in reader continues from the resume chapter' do
      @viewer = users(:user_one)
      reading_progresses(:one).update!(chapter: @resume, resume_at: 1.hour.ago, resume_percent: 40)
      ReadingChapterRead.where(user: @viewer).delete_all

      assert_equal chapter_path(@resume, resume: 1), showcase_read_href(@fiction)
      assert_equal 'Продовжити', showcase_read_label(@fiction)
      assert_equal I18n.t('fictions.showcase.stopped_at', chapter: @resume.display_title_no_volume),
                   showcase_continue_note(@fiction)
    end

    test 'guest has no continue note' do
      @viewer = nil

      assert_nil showcase_continue_note(@fiction)
    end

    private

    def current_user
      @viewer
    end
  end
end
