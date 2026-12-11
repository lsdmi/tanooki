# frozen_string_literal: true

# Personal library: reading history, status updates, and recommendations.
class LibraryController < ApplicationController
  helper Library::ChapterCatalogHelper,
         Library::ChapterNavigationHelper,
         Library::ReadingStateHelper

  before_action :authenticate_user!
  before_action :pokemon_appearance, only: [:index]

  def index
    data = Library::SectionDataBuilder.new(current_user, section_param).call

    @section = data[:section]
    @history = data[:history]
    @history_presenter = data[:history_presenter]
    @section_counts = section_counts(@history_presenter)
    paginate_readings(data[:section_data])
    # Covers carry the unread new chapters, which the button reads in the background; Back must refetch.
    response.headers['Cache-Control'] = 'no-store'
    @related_fictions = related_fictions
  end

  # A move or a removal drops the row from the tab with a toast, so the reader stays on their page. The whole list is
  # redrawn when the tab empties (for its empty state) or nothing moved.
  def update_status
    reading_progress = current_user.readings.find(params.expect(:id))
    section = current_section_param
    @status_update_result = update_reading_status(reading_progress)
    data = Library::SectionDataBuilder.new(current_user, section).call
    notice = moved_notice(reading_progress, section)
    return render_row_removal(reading_progress, notice) if notice && data[:section_data].any?

    refresh_library_list(data, section, notice)
  end

  private

  def paginate_readings(readings)
    @pagy, @paginated_readings = pagy_array(Library::UpdateOrder.call(readings), limit: 12)
    Library::EntryPreload.call(@paginated_readings, viewer: current_user)
    @follow_state = Library::FollowState.new(current_user, @paginated_readings)
  end

  def update_reading_status(reading_progress)
    Reading::UpdateStatus.new(reading_progress, params[:status], current_user).call
  end

  def section_counts(history_presenter)
    Library::ReadingState.status_filters.to_h { |_, status| [status, history_presenter.section(status).size] }
  end

  def current_section_param
    section = params[:current_section].to_s
    ReadingProgress.statuses.key?(section) ? section.to_sym : :active
  end

  def moved_notice(reading_progress, section)
    return unless @status_update_result.success?
    return t('library.shelf_menu.removed') if reading_progress.destroyed?

    status = reading_progress.status.to_sym
    t('library.shelf_menu.moved', shelf: Library::ReadingState.status_label_for(status)) unless status == section
  end

  def render_row_removal(reading_progress, notice)
    render turbo_stream: [turbo_stream.remove("reading-progress-#{reading_progress.id}"), *turbo_stream_notice(notice)]
  end

  # The sidebar caches ids, not records: a cached record comes back without the preload it was saved with, and
  # the cover and avatar then query one by one.
  def related_fictions
    ids = Rails.cache.fetch("user:#{current_user.id}:related_fictions_v2:#{@section}", expires_in: 5.minutes) do
      Library::RelatedFictionsFromReadings.new(
        @history_presenter.section(:active),
        6,
        exclude_ids: @history.to_set(&:fiction_id)
      ).call_ids
    end
    ordered_records(Fiction.includes(cover_attachment: :blob), ids)
  end

  def ordered_records(scope, ids)
    scope.where(id: ids).index_by(&:id).values_at(*ids).compact
  end

  def section_param
    params.fetch(:section, :active).to_sym
  end

  def refresh_library_list(data, section, notice)
    @section_counts = section_counts(data[:history_presenter])
    paginate_readings(data[:section_data])
    render_library_list(section, notice)
  end

  def render_library_list(section, notice)
    streams = turbo_stream_list_refresh(library_list_stream(section))
    streams.concat(turbo_stream_notice(notice)) if notice
    streams.concat(invalid_reading_status_notice) if @status_update_result.failure?
    render turbo_stream: streams
  end

  def library_list_stream(section)
    turbo_stream.update('library-list', partial: 'library/list', locals: library_list_locals(section))
  end

  def library_list_locals(section)
    {
      paginated_readings: @paginated_readings, pagy: @pagy, section: section,
      follow_state: @follow_state, section_counts: @section_counts
    }
  end

  def invalid_reading_status_notice
    turbo_stream_notice(t('reading_progress.alerts.invalid_status'))
  end
end
