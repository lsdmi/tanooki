# frozen_string_literal: true

require 'test_helper'

class FictionShowcaseKitTest < ActiveSupport::TestCase
  test 'showcase kit is ready only with both banner and lettering' do
    fiction = fictions(:one)
    fiction.banner.purge
    fiction.lettering.purge

    assert_not fiction.showcase_kit_ready?

    fiction.banner.attach(valid_cover_upload)

    assert_not fiction.reload.showcase_kit_ready?

    fiction.lettering.attach(valid_cover_upload)

    assert_predicate fiction.reload, :showcase_kit_ready?
  end
end
