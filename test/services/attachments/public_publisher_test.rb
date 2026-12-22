# frozen_string_literal: true

require 'test_helper'

module Attachments
  class PublicPublisherTest < ActiveSupport::TestCase
    setup do
      @fiction = fictions(:one)
      @cover_blob = @fiction.cover.blob
      @cover_blob.update_column(:service_name, 'digitalocean')
      @epub_blob = ActiveStorage::Blob.create_and_upload!(
        io: StringIO.new('epub'),
        filename: 'book.epub',
        content_type: 'application/epub+zip'
      )
      @epub_blob.update_column(:service_name, 'digitalocean')
      export = EpubExportRequest.create!(
        user: users(:user_one),
        rich_text_ids: [action_text_rich_texts(:rich_text_four).id]
      )
      export.file.attach(@epub_blob)
      @unattached = ActiveStorage::Blob.create_and_upload!(
        io: StringIO.new('orphan'),
        filename: 'orphan.webp',
        content_type: 'image/webp'
      )
      @unattached.update_column(:service_name, 'digitalocean')
    end

    test 'selects attached image blobs and skips epubs and unattached files' do
      ids = PublicPublisher.new.public_blobs.pluck(:id)

      assert_includes ids, @cover_blob.id
      assert_not_includes ids, @epub_blob.id
      assert_not_includes ids, @unattached.id
    end
  end
end
