# frozen_string_literal: true

# Handles translation team pages and authenticated team management.
class ScanlatorsController < ApplicationController
  helper Scanlators::SelectOptionsHelper, Scanlators::WorksCatalogHelper, Ui::StrokeIconHelper,
         Fictions::ListPaginationHelper

  include FictionQuery
  include Scanlators::ShowCatalog
  include Scanlators::FindTeam
  include Scanlators::TeamPersistence

  before_action :authenticate_user!, except: :show
  before_action :set_scanlator, only: %i[show edit update destroy]
  before_action :verify_permissions, only: %i[edit update destroy]
  before_action :pokemon_appearance, only: [:show]
  before_action :set_chapter_return_path, only: %i[new create]

  def index
    session[:studio_tab] = 'teams'
    redirect_to studio_index_path(tab: 'teams')
  end

  def show
    prepare_scanlator_show
  end

  def member_options
    render json: Scanlators::MemberSearch.call(query: params[:q])
  end

  def lookup
    matches = Scanlators::TitleLookup.new(params[:q]).call
    render partial: 'scanlators/title_matches', locals: title_match_locals(matches)
  end

  def new
    @scanlator = Scanlator.new
  end

  def edit; end

  def create
    persist_new_scanlator
  end

  def update
    persist_existing_scanlator
  end

  def destroy
    @scanlator.destroy
    @pagy, @scanlators = pagy(
      scanlators_scope,
      limit: 30,
      request_path: tab_studio_path('teams'),
      page: params[:page] || 1
    )

    render turbo_stream: turbo_stream_destroy_success(refresh_list, t('scanlators.notices.destroy_success'))
  end

  private

  def redirect_after_create
    if @return_to
      redirect_to @return_to, notice: t('scanlators.notices.create_success_chapter')
    else
      redirect_to scanlator_path(@scanlator), notice: t('scanlators.notices.create_success')
    end
  end

  # Only the new chapter form, so `return_to` can't become an open redirect.
  def set_chapter_return_path
    path = params[:return_to].to_s
    @return_to = path if path.match?(%r{\A/chapters/new\?fiction=[\w-]+\z})
  end

  def refresh_list
    turbo_stream.update(
      'scanlators-list',
      partial: 'scanlators/team_grid',
      locals: { scanlators: @scanlators, pagy: @pagy }
    )
  end

  def scanlators_scope
    if current_user.admin?
      Scanlator.includes(:avatar_attachment).order(:title)
    else
      current_user.scanlators.includes(:avatar_attachment).order(:title)
    end
  end

  def verify_permissions
    redirect_to root_path unless current_user.admin? || current_user.scanlators.include?(@scanlator)
  end

  def ensure_creator_in_member_ids
    ids = Array(@scanlator.member_ids).map(&:to_i)
    return if ids.include?(current_user.id)

    @scanlator.member_ids = (ids + [current_user.id]).map(&:to_s)
  end
end
