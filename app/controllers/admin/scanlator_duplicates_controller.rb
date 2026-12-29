# frozen_string_literal: true

module Admin
  # Candidate duplicate scanlator teams, with merge and «not a duplicate» for an admin.
  class ScanlatorDuplicatesController < ApplicationController
    before_action :authenticate_user!, :verify_user_permissions

    def index
      @groups = Scanlators::DuplicateGroups.new.call.map { |rows| [rows, Scanlators::DuplicateSurvivor.call(rows)] }
    end

    def merge
      rows = candidate_rows
      return stale_group unless rows

      merge_group(rows)
    rescue Scanlators::Merge::Conflict
      redirect_to admin_scanlator_duplicates_path, alert: t('admin.scanlator_duplicates.merge_action.conflict')
    rescue ArgumentError
      redirect_to admin_scanlator_duplicates_path, alert: t('admin.scanlator_duplicates.merge_action.failed')
    end

    def dismiss
      rows = candidate_rows
      return stale_group unless rows

      ScanlatorDuplicateDismissal.dismiss(rows.map(&:scanlator), user: current_user)
      redirect_to admin_scanlator_duplicates_path, notice: t('admin.scanlator_duplicates.dismiss_action.done')
    end

    private

    def candidate_rows
      Scanlators::DuplicateGroups.find(scanlator_ids)
    end

    def scanlator_ids
      Array(params[:scanlator_ids]).map(&:to_i)
    end

    def merge_group(rows)
      target = Scanlators::DuplicateSurvivor.call(rows)
      sources = rows.map(&:scanlator).reject { |team| team.id == target.id }
      Scanlator.transaction { sources.each { |source| Scanlators::Merge.call(source:, target:, admin: current_user) } }
      redirect_to admin_scanlator_duplicates_path,
                  notice: t('admin.scanlator_duplicates.merge_action.done', title: target.title, count: sources.size)
    end

    def stale_group
      redirect_to admin_scanlator_duplicates_path, alert: t('admin.scanlator_duplicates.stale')
    end
  end
end
