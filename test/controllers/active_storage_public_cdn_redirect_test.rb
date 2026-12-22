# frozen_string_literal: true

require 'test_helper'

class ActiveStoragePublicCdnRedirectTest < ActionDispatch::IntegrationTest
  test 'public image blob redirect goes to the CDN host' do
    blob = ActiveStorage::Blob.create_and_upload!(
      io: Rails.root.join('test/fixtures/files/cover_valid.webp').open,
      filename: 'cover.webp',
      content_type: 'image/webp',
      service_name: 'test_public_images'
    )

    with_cdn_host('https://cdn.baka.test') do
      get rails_blob_path(blob)

      assert_redirected_to "https://cdn.baka.test/#{blob.key}"
    end
  end

  test 'private blob redirect stays off the CDN host' do
    blob = ActiveStorage::Blob.create_and_upload!(
      io: StringIO.new('epub'),
      filename: 'book.epub',
      content_type: 'application/epub+zip'
    )

    with_cdn_host('https://cdn.baka.test') do
      get rails_blob_path(blob)

      assert_response :redirect
      assert_no_match(/cdn\.baka\.test/, response.location)
    end
  end

  private

  def with_cdn_host(host)
    config = Rails.configuration.x.public_images
    previous = config.cdn_host
    config.cdn_host = host
    yield
  ensure
    config.cdn_host = previous
  end
end
