# frozen_string_literal: true

require 'test_helper'

module Fictions
  class WholeEpubHelperTest < ActionView::TestCase
    include WholeEpubHelper

    setup do
      @fiction = fictions(:one)
      @fiction.update_columns(completed_at: 1.day.ago)
      Library::RequestMemo.reset
    end

    test 'a signed-in reader gets the eligibility of a finished fiction' do
      stub_signed_in(true) { assert_equal @fiction, whole_epub_eligibility(@fiction).fiction }
    end

    test 'a guest gets nothing' do
      stub_signed_in(false) { assert_nil whole_epub_eligibility(@fiction) }
    end

    test 'an unfinished fiction gets nothing' do
      @fiction.update_columns(completed_at: nil)

      stub_signed_in(true) { assert_nil whole_epub_eligibility(@fiction) }
    end

    test 'the label says the file is built on demand when there is none yet' do
      label = whole_epub_version_label(Books::FictionEpubEligibility.new(@fiction))

      assert_equal 'Файл буде зібрано при завантаженні', label
    end

    test 'the label shows when the ready file was built' do
      eligibility = Books::FictionEpubEligibility.new(@fiction)
      ready_shared_export(eligibility, built_at: Time.zone.local(2026, 9, 20, 12))

      assert_equal 'Версія від 20 вересня 2026', whole_epub_version_label(eligibility)
    end

    test 'a file still being built is not shown as a version' do
      eligibility = Books::FictionEpubEligibility.new(@fiction)
      EpubExportRequest.find_or_create_shared_for!(eligibility)

      assert_equal 'Файл буде зібрано при завантаженні', whole_epub_version_label(eligibility)
    end

    test 'prebuild hint shows when there is no ready shared file' do
      eligibility = Books::FictionEpubEligibility.new(@fiction)

      assert_equal 'Якщо не завантажите зараз — популярні твори можуть зібратися вночі.',
                   whole_epub_prebuild_hint(eligibility)
    end

    test 'prebuild hint is hidden when a ready file exists' do
      eligibility = Books::FictionEpubEligibility.new(@fiction)
      ready_shared_export(eligibility, built_at: Time.zone.local(2026, 9, 20, 12))

      assert_nil whole_epub_prebuild_hint(eligibility)
    end

    private

    def user_signed_in?
      @signed_in
    end

    def stub_signed_in(value)
      @signed_in = value
      yield
    end

    def ready_shared_export(eligibility, built_at:)
      export, = EpubExportRequest.find_or_create_shared_for!(eligibility)
      export.update!(status: :ready, filename: 'book.epub', built_at:)
      export.file.attach(io: StringIO.new('epub'), filename: 'book.epub', content_type: 'application/epub+zip',
                         identify: false)
    end
  end
end
