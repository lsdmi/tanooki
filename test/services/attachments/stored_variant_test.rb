# frozen_string_literal: true

require 'test_helper'

module Attachments
  class StoredVariantTest < ActiveSupport::TestCase
    setup do
      @fiction = fictions(:one)
      @blob = @fiction.cover.blob
    end

    test 'finds a stored variant when the format is a string and listed first' do
      attach_stored_variant(format: 'webp', resize_to_limit: [400, 600])

      image = StoredVariant.image(@blob, resize_to_limit: [400, 600], format: :webp)

      assert_predicate image, :attached?
      assert_equal 'image/webp', image.content_type
    end

    test 'returns nothing when no stored variant of that format exists' do
      record = attach_stored_variant(format: 'avif', resize_to_limit: [160, 240])
      record.image.blob.update!(content_type: 'image/avif')

      assert_nil StoredVariant.image(@blob, resize_to_limit: [400, 600], format: :webp)
    end

    test 'falls back to the nearest stored variant of the same format' do
      attach_stored_variant(format: 'webp', resize_to_limit: [400, 600])

      image = StoredVariant.image(@blob, resize_to_limit: [160, 240], format: :webp)

      assert_predicate image, :attached?
    end

    private

    def attach_stored_variant(transformations)
      digest = ActiveStorage::Variation.wrap(transformations).digest
      record = @blob.variant_records.create!(variation_digest: digest)
      record.image.attach(
        io: Rails.root.join('test/fixtures/files/cover_valid.webp').open,
        filename: 'cover_valid.webp',
        content_type: 'image/webp'
      )
      record
    end
  end
end
