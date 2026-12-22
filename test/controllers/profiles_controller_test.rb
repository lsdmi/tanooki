# frozen_string_literal: true

require 'test_helper'

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  include RaidHelpers

  setup do
    @user = users(:user_one)
    @sqid = Sqids.new.encode([@user.id])
  end

  test 'should get show with valid user' do
    get "/profile/#{@sqid}"

    assert_response :success
    assert_equal @user, assigns(:user)
    assert_select 'header img[alt=?][width="160"]', @user.name
  end

  test 'should redirect to root with invalid user' do
    get '/profile/invalid_sqid'

    assert_response :redirect
    assert_redirected_to root_path
  end

  test 'show shells pokemon stats as a lazy turbo frame' do
    get profile_url(@sqid)

    assert_select 'turbo-frame#profile-pokemon-stats[src=?]', pokemon_stats_profile_path(@sqid)
    assert_nil assigns(:pokemon_count)
  end

  test 'pokemon_stats frame returns the dex card' do
    get pokemon_stats_profile_url(@sqid)

    assert_select 'turbo-frame#profile-pokemon-stats', text: /Покедекс/
    assert_not_nil assigns(:pokemon_count)
  end

  test 'pokemon_stats shows the raid badge with the declined boss name' do
    boss = create_raid_boss(dex_id: 145)
    raid = PokemonRaid.create!(pokemon: boss, starts_at: 1.day.ago, ends_at: 6.days.from_now, hp_total: 20_000)
    PokemonRaidBadge.create!(user: @user, pokemon: boss, pokemon_raid: raid, tier: 'strike', created_at: Time.current)

    get pokemon_stats_profile_url(@sqid)

    assert_select 'li', text: 'Переміг Запдоса'
  end

  test 'recent chapter comments render the fiction title' do
    chapter = chapters(:two)
    Comment.create!(user: @user, commentable: chapter, content: 'Profile chapter comment')

    get profile_url(@sqid)

    assert_response :success
    assert_select 'a', text: /#{Regexp.escape(chapter.fiction_title)}/
  end
end
