# frozen_string_literal: true

require 'test_helper'

class AudiobookRequestsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @member = users(:user_two)
    @member.update!(site_credits: 1, buymeacoffee_tier: nil)
    @chapter = chapters(:one)
    @chapter.content = "<p>#{'Текст для озвучки розділу. ' * 40}</p>"
    @chapter.save!
    @fiction = @chapter.fiction
  end

  test 'spending one credit on a fiction opens a request' do
    sign_in @member

    post audio_requests_url, params: { fiction_id: @fiction.id }

    assert_redirected_to audio_path
    assert_equal [0, true, false], request_state
  end

  test 'repeat request of the same fiction does not spend again' do
    Audiobooks::RequestFiction.call(user: @member, fiction: @fiction)
    @member.update!(site_credits: 1)
    sign_in @member

    post audio_requests_url, params: { fiction_id: @fiction.id }

    assert_equal 1, @member.reload.site_credits
  end

  private

  def request_state
    [
      @member.reload.site_credits,
      AudiobookRequest.pending.exists?(user: @member, fiction: @fiction),
      AudiobookEntitlement.exists?(user: @member, chapter: @chapter)
    ]
  end
end
