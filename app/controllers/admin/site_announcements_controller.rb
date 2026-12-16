# frozen_string_literal: true

module Admin
  # CRUD for home broadcast campaigns (title, CTA, date window, priority).
  class SiteAnnouncementsController < ApplicationController
    before_action :authenticate_user!, :verify_user_permissions
    before_action :set_announcement, only: %i[edit update destroy]

    def index
      @announcements = SiteAnnouncement.order(starts_at: :asc, ends_at: :asc, id: :asc)
    end

    def new
      @announcement = SiteAnnouncement.new(
        starts_at: Time.current, ends_at: 2.weeks.from_now, audience: 'everyone', priority: 0, kind: 'news'
      )
    end

    def edit; end

    def create
      @announcement = SiteAnnouncement.new(announcement_params)
      if @announcement.save
        redirect_to admin_site_announcements_path, notice: t('admin.site_announcements.created'), status: :see_other
      else
        render :new, status: :unprocessable_content
      end
    end

    def update
      if @announcement.update(announcement_params)
        redirect_to admin_site_announcements_path, notice: t('admin.site_announcements.updated'), status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @announcement.destroy!
      redirect_to admin_site_announcements_path, notice: t('admin.site_announcements.destroyed'), status: :see_other
    end

    private

    def set_announcement
      @announcement = SiteAnnouncement.find(params.expect(:id))
    end

    def announcement_params
      params.expect(site_announcement: %i[slug title body cta_label cta_path starts_at ends_at priority audience kind])
    end
  end
end
