# frozen_string_literal: true

# Shared Studio UI behavior: resolves the active tab from params/session, loads tab payload
# via {Studio::TabContent}, and assigns controller instance variables for the tab partial.
module StudioTabLoadable
  extend ActiveSupport::Concern

  STUDIO_TAB_HASH_DEFAULTS = %i[
    cover_quality_flags listing_nudge_flags fiction_open_report_counts paragraph_report_digests inbox_counts
  ].freeze

  STUDIO_TAB_COLLECTION_DEFAULTS = (%i[
    fictions publications avatars scanlators bookshelves epub_export_requests api_tokens
    site_credit_ledger_entries
    inbox_entries inbox_review_comment_ids inbox_review_ratings
    inbox_last_read_comment_id inbox_last_read_report_id works_filter
  ] + STUDIO_TAB_HASH_DEFAULTS).freeze

  private

  # The URL is the state: /studio/<section> first, then legacy ?tab=, then the default section.
  def set_active_tab
    requested = Studio::TabCatalog.tab_for_section(params[:section]) || params[:tab].presence || default_tab
    @active_tab = Studio::TabCatalog.normalize_tab_id(requested)
  end

  # Bare /studio lands on the works list, the section used most.
  def default_tab
    'writings'
  end

  def load_tab_content
    service = Studio::TabContent.new(current_user, @active_tab, params)
    service.call
    assign_instance_variables_from_service(service)
  end

  def assign_instance_variables_from_service(service)
    service.to_controller_assignments.each do |name, value|
      instance_variable_set(:"@#{name}", value)
    end

    assign_instance_variables
  end

  def assign_instance_variables
    STUDIO_TAB_COLLECTION_DEFAULTS.each do |name|
      ivar = :"@#{name}"
      default = STUDIO_TAB_HASH_DEFAULTS.include?(name) ? {} : []
      instance_variable_set(ivar, instance_variable_get(ivar) || default)
    end
  end
end
