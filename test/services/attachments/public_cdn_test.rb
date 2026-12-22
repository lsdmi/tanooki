# frozen_string_literal: true

require 'test_helper'

module Attachments
  class PublicCdnTest < ActiveSupport::TestCase
    setup do
      @blob = ActiveStorage::Blob.create_and_upload!(
        io: Rails.root.join('test/fixtures/files/cover_valid.webp').open,
        filename: 'cover.webp',
        content_type: 'image/webp',
        service_name: 'test_public_images'
      )
    end

    test 'returns no CDN url when the host is unset' do
      assert_nil PublicCdn.url_for(@blob)
    end

    test 'returns a CDN url for a public blob' do
      with_cdn_host('https://cdn.baka.test') do
        assert_equal "https://cdn.baka.test/#{@blob.key}", PublicCdn.url_for(@blob)
      end
    end

    test 'leaves private blobs on the storage redirect' do
      blob = ActiveStorage::Blob.create_and_upload!(
        io: StringIO.new('epub'),
        filename: 'book.epub',
        content_type: 'application/epub+zip',
        service_name: 'test'
      )

      with_cdn_host('https://cdn.baka.test') do
        assert_nil PublicCdn.url_for(blob)
      end
    end

    test 'rewrites the legacy chapter CDN host' do
      html = %(<img src="#{PlatformConfig::LEGACY_ASSET_CDN_HOST}/abc123">)

      with_cdn_host('https://cdn.baka.test') do
        assert_equal '<img src="https://cdn.baka.test/abc123">', PublicCdn.rewrite_html(html)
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
end
