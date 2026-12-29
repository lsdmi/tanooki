# frozen_string_literal: true

module Scanlators
  # Create and update a team, blocking a duplicate title until «Це інша команда».
  module TeamPersistence
    extend ActiveSupport::Concern

    private

    def persist_new_scanlator
      @scanlator = Scanlator.new(scanlator_params)
      ensure_creator_in_member_ids unless current_user.admin?
      return render_duplicate_title(:new) if blocking_title_match?

      if @scanlator.save
        finish_create
      else
        render 'new', status: :unprocessable_content
      end
    end

    def finish_create
      Scanlators::SyncMembers.new(
        scanlator_params[:member_ids], @scanlator, user: current_user, initial: true
      ).call
      redirect_after_create
    end

    def persist_existing_scanlator
      previous_title = @scanlator.title
      @scanlator.assign_attributes(scanlator_params)
      return render_duplicate_title(:edit) if title_changed?(previous_title) && blocking_title_match?

      if @scanlator.save
        Scanlators::SyncMembers.new(scanlator_params[:member_ids], @scanlator, user: current_user).call
        redirect_to scanlator_path(@scanlator), notice: t('scanlators.notices.update_success')
      else
        render 'edit', status: :unprocessable_content
      end
    end

    def blocking_title_match?
      @title_matches = Scanlators::ExactTitleMatch.new(title: @scanlator.title, except: @scanlator).call
      @title_matches.any? && !different_team?
    end

    def title_changed?(previous_title)
      @scanlator.title.to_s != previous_title.to_s
    end

    def different_team?
      ActiveModel::Type::Boolean.new.cast(params.dig(:scanlator, :different_team))
    end

    def render_duplicate_title(template)
      render template, status: :unprocessable_content
    end

    def title_match_locals(matches)
      { matches:, chapter_counts: Scanlators::ReleasedChapterCounts.for(matches.map(&:id)) }
    end

    def scanlator_params
      params.expect(
        scanlator: [
          :avatar, :banner, :bank_url, :description, :notice, :convertable, :extra_url, :telegram_id,
          :title,
          { member_ids: [] }
        ]
      )
    end
  end
end
