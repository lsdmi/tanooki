# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class RefundRequestTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @user.update!(site_credits: 1)
      @chapter = chapters(:three)
      @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
      @chapter.scanlator_ids = [scanlators(:one).id]
      @chapter.save!
      @request = RequestFiction.call(user: @user, fiction: @chapter.fiction).request
    end

    test 'returns the credit and closes a pending request' do
      result = RefundRequest.call(request: @request)

      assert result.ok
      assert_equal 1, @user.reload.site_credits
      assert_nil AudiobookRequest.find_by(id: @request.id)
    end
  end
end
