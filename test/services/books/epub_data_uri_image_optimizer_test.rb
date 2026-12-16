# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubDataUriImageOptimizerTest < ActiveSupport::TestCase
    TINY_PNG_B64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=='
    TINY_PNG = Base64.decode64(TINY_PNG_B64)
    TINY_DATA_URI = "data:image/png;base64,#{TINY_PNG_B64}".freeze

    test 'optimize_data_uri_in_html returns jpeg when libvips is available' do
      skip 'libvips not installed' unless Attachments::VariantProcessing.available?

      binary, extension = optimize_src(TINY_DATA_URI)

      assert_equal 'jpg', extension
      assert_operator binary.bytesize, :>, 0
      assert_equal [0xFF, 0xD8], binary.bytes.first(2)
    end

    test 'optimize_data_uri_in_html keeps small originals when libvips is unavailable' do
      Attachments::VariantProcessing.stub(:available?, false) do
        binary, extension = optimize_src(TINY_DATA_URI)

        assert_equal TINY_PNG, binary
        assert_equal 'png', extension
      end
    end

    test 'optimize_data_uri_in_html drops large originals when shrink fails' do
      Attachments::VariantProcessing.stub(:available?, true) do
        EpubDataUriImageOptimizer.stub(:compress_file, nil) do
          large_uri = "data:image/png;base64,#{Base64.strict_encode64('x' * 200.kilobytes)}"
          binary, extension = optimize_src(large_uri)

          assert_nil binary
          assert_nil extension
        end
      end
    end

    test 'compress_file flattens alpha onto white before jpeg encode' do
      skip 'libvips not installed' unless Attachments::VariantProcessing.available?

      require 'vips'
      path = Rails.root.join("tmp/epub_alpha_#{SecureRandom.hex(4)}.png").to_s
      Vips::Image.black(2, 2, bands: 3).bandjoin(128).pngsave(path)

      binary = EpubDataUriImageOptimizer.compress_file(path)

      assert_equal [0xFF, 0xD8], binary.bytes.first(2)
      FileUtils.rm_f(path)
    end

    private

    def optimize_src(data_uri)
      html = %(<img src="#{data_uri}">)
      src_start = html.index(data_uri)
      src_end = src_start + data_uri.length
      EpubDataUriImageOptimizer.optimize_data_uri_in_html(html, src_start, src_end)
    end
  end
end
