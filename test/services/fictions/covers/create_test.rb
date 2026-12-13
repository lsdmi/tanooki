# frozen_string_literal: true

require 'test_helper'

module Fictions
  module Covers
    class CreateTest < ActiveSupport::TestCase
      setup do
        @fiction = fictions(:two)
      end

      test 'an upload over 2 MB is refused even when it would be small after conversion' do
        Tempfile.create(['big', '.jpg'], binmode: true) do |file|
          file.write(Random.bytes(CoverImageValidator::MAX_BYTE_SIZE + 1.megabyte))
          file.rewind
          upload = Rack::Test::UploadedFile.new(file.path, 'image/jpeg')

          result = nil
          assert_no_difference('FictionCover.count') do
            result = Create.call(fiction: @fiction, image: upload)
          end

          assert_not result.ok
          assert_includes result.error.join, 'не може перевищувати 2 МБ'
        end
      end

      test 'a png upload is stored as webp at a later position' do
        skip 'libvips not installed' unless Attachments::VariantProcessing.available?

        first = Create.call(fiction: @fiction, image: valid_cover_upload).cover
        second = Create.call(fiction: @fiction, image: valid_png_cover_upload).cover

        assert_equal 'image/webp', second.image.content_type
        assert_operator second.position, :>, first.position
      end

      test 'the ninth standalone cover is refused and nothing is saved' do
        8.times { |index| FictionCover.create!(fiction: @fiction, position: index, image: valid_cover_upload) }

        assert_no_difference('FictionCover.count') do
          result = Create.call(fiction: @fiction, image: valid_cover_upload)

          assert_not result.ok
          assert_includes result.error.join, 'не більше 8 обкладинок без тому'
        end
      end
    end
  end
end
