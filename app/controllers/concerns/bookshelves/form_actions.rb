# frozen_string_literal: true

module Bookshelves
  # Create/update fiction-id sync and selected-fiction loading for bookshelf forms.
  module FormActions
    extend ActiveSupport::Concern

    private

    def sync_bookshelf_fictions
      Bookshelves::SyncFictions.call(
        bookshelf: @bookshelf,
        fiction_ids: submitted_fiction_ids
      )
    end

    def submitted_fiction_ids
      return [] unless params[:bookshelf]&.key?(:fiction_ids)

      Array(params.dig(:bookshelf, :fiction_ids)).compact_blank
    end

    def load_selected_fictions
      ids = selected_fiction_ids
      @selected_fictions = if ids.any?
                             Fiction.where(id: ids).includes(cover_attachment: :blob).order(:title)
                           else
                             Fiction.none
                           end
    end

    def selected_fiction_ids
      return Array(params.dig(:bookshelf, :fiction_ids)).compact_blank if params[:bookshelf]&.key?(:fiction_ids)
      return @bookshelf.fictions.pluck(:id) if @bookshelf&.persisted?

      []
    end

    def pagy_studio_bookshelves
      scope = current_user.admin? ? Bookshelf.ordered : current_user.bookshelves.ordered
      pagy(scope, limit: 20, request_path: studio_section_path(section: 'shelves'), page: params[:page] || 1)
    end

    def refresh_list
      turbo_stream.update(
        'bookshelves-list',
        partial: 'studio/tabs/bookshelves',
        locals: { bookshelves: @bookshelves, pagy: @pagy }
      )
    end
  end
end
