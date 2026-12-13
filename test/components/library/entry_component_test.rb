# frozen_string_literal: true

require 'test_helper'

module Library
  class EntryComponentTest < ViewComponent::TestCase
    setup do
      @user = users(:user_one)
      @reading = reading_progresses(:one)
      ReadingChapterRead.where(user: @user).delete_all
    end

    test 'a reading not opened yet offers to start from the first chapter' do
      @reading.update!(status: :active, chapter: chapters(:one), resume_at: nil)
      render_entry

      assert_selector 'p', text: '2 розділи · ще не почали'
      assert_selector "a[href^='/chapters/#{chapters(:one).slug}']", text: 'Почати читати'
    end

    test 'a reading in progress names the next chapter and continues there' do
      @reading.update!(status: :active, chapter: chapters(:one), resume_at: Time.current)
      render_entry

      assert_selector 'p', text: '0 з 2 · далі розділ 1'
      assert_link 'Продовжити', href: "/chapters/#{chapters(:one).slug}?resume=1"
    end

    test 'the title and the cover open the fiction, and the row itself is not a link' do
      @reading.update!(status: :active)
      render_entry

      assert_selector "a[href='/fictions/#{@reading.fiction.slug}']", text: @reading.fiction.title
      assert_selector "a[href='/fictions/#{@reading.fiction.slug}'] img"
      assert_no_selector 'a.after\\:absolute'
    end

    test 'the catalog card keeps the main cover when the fiction has extra covers' do
      @reading.update!(status: :active)
      @reading.fiction.cover.attach(valid_cover_upload)
      render_entry
      before = page.all('img', visible: :all).pluck('src')

      FictionCover.create!(fiction: @reading.fiction, position: 0, image: valid_cover_upload)
      render_entry

      assert_equal before, page.all('img', visible: :all).pluck('src')
    end

    test 'the shelf menu sits beside the title, outside any link' do
      @reading.update!(status: :active)
      render_entry

      assert_selector "#library-shelf-menu-#{@reading.id}[role=dialog]", visible: :all
    end

    test 'the cover is marked, the meta line names the new chapter and the button reads it' do
      @reading.update!(status: :active, chapter: chapters(:one), resume_at: Time.current)
      Notification.create!(user: @user, fiction: @reading.fiction, chapter: chapters(:two))
      render_entry(follow_state: FollowState.new(@user, [@reading]))

      assert_selector "li[data-read='false'][data-controller='notification-read'] span[data-unread-dot]"
      assert_selector 'p', text: 'Новий розділ 2'
      assert_selector "a[data-action='notification-read#mark']", text: 'Продовжити'
    end

    test 'several new chapters are counted from the first of them' do
      @reading.update!(status: :active, chapter: chapters(:one), resume_at: Time.current)
      [chapters(:one), chapters(:two)].each do |chapter|
        Notification.create!(user: @user, fiction: chapter.fiction, chapter:)
      end
      render_entry(follow_state: FollowState.new(@user, [@reading]))

      assert_selector 'p', text: '2 нові розділи · від розділу 1'
    end

    test 'the card has no progress bar' do
      @reading.update!(status: :active, chapter: chapters(:one), resume_at: Time.current)
      render_entry

      assert_no_selector '[role=progressbar]'
    end

    test 'without unread chapters there is no mark' do
      @reading.update!(status: :active)
      render_entry(follow_state: FollowState.new(@user, [@reading]))

      assert_no_selector 'li[data-read]'
      assert_no_selector "a[data-action='notification-read#mark']"
    end

    test 'the menu offers to stop following a followed fiction' do
      @reading.update!(status: :active)
      render_entry(follow_state: FollowState.new(@user, [@reading]))

      assert_selector "#library-follow-#{@reading.fiction_id} button", text: 'Не слідкувати за цим твором',
                                                                       visible: :all
    end

    test 'the menu offers to follow a muted fiction again' do
      @reading.update!(status: :active)
      NotificationMute.create!(user: @user, fiction: @reading.fiction)
      render_entry(follow_state: FollowState.new(@user, [@reading]))

      assert_selector "#library-follow-#{@reading.fiction_id} button", text: 'Слідкувати знову', visible: :all
    end

    test 'a muted fiction is marked next to the meta line' do
      @reading.update!(status: :active)
      NotificationMute.create!(user: @user, fiction: @reading.fiction)
      render_entry(follow_state: FollowState.new(@user, [@reading]))

      assert_selector "#library-muted-#{@reading.fiction_id} [data-muted-mark]", text: 'Без сповіщень'
    end

    test 'a followed fiction keeps an empty slot for the mark, with no mark' do
      @reading.update!(status: :active)
      render_entry(follow_state: FollowState.new(@user, [@reading]))

      assert_selector "#library-muted-#{@reading.fiction_id}", visible: :all
      assert_no_selector '[data-muted-mark]'
    end

    private

    def render_entry(follow_state: nil)
      render_inline(EntryComponent.new(reading: @reading, section: :active, viewer: @user, follow_state:))
    end
  end
end
