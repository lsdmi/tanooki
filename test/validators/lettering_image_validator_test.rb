# frozen_string_literal: true

require 'test_helper'

class LetteringImageValidatorTest < ActiveSupport::TestCase
  include ShowcaseUploadHelper

  test 'valid when file is blank' do
    validator = LetteringImageValidator.new(nil)

    assert_predicate validator, :valid?
  end

  test 'valid for a transparent png within the strip height' do
    validator = LetteringImageValidator.new(showcase_lettering_upload)

    assert_predicate validator, :valid?
    assert_empty validator.errors
  end

  test 'invalid when the lettering is opaque' do
    validator = LetteringImageValidator.new(opaque_lettering_upload)

    assert_not validator.valid?
    assert_includes validator.errors, 'Напис має бути прозорим WebP або PNG.'
  end

  test 'invalid when the lettering is taller than the strip' do
    path = Rails.root.join('tmp/showcase_lettering_tall.png')
    Vips::Image.black(480, 400, bands: 4).cast(:uchar).write_to_file(path.to_s)
    file = Rack::Test::UploadedFile.new(path, 'image/png')
    validator = LetteringImageValidator.new(file)

    assert_not validator.valid?
    assert_includes validator.errors, 'Висота напису має бути не більшою за 330px.'
  end
end
