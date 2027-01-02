# frozen_string_literal: true

require 'test_helper'

class AiTranslationExemptionsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @fiction = fictions(:one)
    @reader = users(:user_two)
    @reader.update!(hide_ai_translations: true)
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    sign_in @reader
    Rails.cache.delete(Fictions::HikkaFeed::KEY)
  end

  teardown do
    Rails.cache.delete(Fictions::HikkaFeed::KEY)
  end

  test 'the sitemap still lists an AI-only work' do
    get '/sitemap.xml'

    assert_response :success
    assert_includes response.body, "/fictions/#{@fiction.slug}"
  end

  test 'the public api still lists an AI-only work' do
    get '/api/v1/fictions'

    assert_response :success
    assert_includes response.body, @fiction.title
  end

  test 'MCP still lists an AI-only work for the team' do
    FictionScanlator.find_or_create_by!(fiction: @fiction, scanlator: scanlators(:two))
    fiction_scanlators(:one).update!(ai_assist: 'assisted')
    token = ApiToken.issue!(user: @reader, name: 'Claude', scopes: %w[chapters:read])

    post '/mcp',
         params: { jsonrpc: '2.0', id: 1, method: 'tools/call',
                   params: { name: 'list_my_fictions', arguments: {} } },
         headers: { 'Authorization' => "Bearer #{token.secret}", 'Accept' => 'application/json, text/event-stream' },
         as: :json

    assert_includes response.body, @fiction.title
  end
end
