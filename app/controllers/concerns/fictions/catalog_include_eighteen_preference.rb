# frozen_string_literal: true

module Fictions
  # Remembers alphabetical «Показувати 18+» for this browser session only.
  module CatalogIncludeEighteenPreference
    extend ActiveSupport::Concern

    SESSION_KEY = :catalog_include_eighteen

    included do
      helper_method :catalog_include_eighteen?
    end

    private

    def catalog_include_eighteen?
      @catalog_include_eighteen
    end

    def resolve_catalog_include_eighteen
      @catalog_include_eighteen =
        if params[:filters_applied].present? || ListFilters.include_eighteen_param_specified?(params)
          ListFilters.include_eighteen?(params).tap { |value| persist_catalog_include_eighteen(value) }
        else
          catalog_include_eighteen_preference?
        end
    end

    # An explicit choice in this session wins (including «off»). Without one, a signed-in reader whose account
    # does not cap the rating sees 18+ by default; guests start with it off.
    def catalog_include_eighteen_preference?
      return session[SESSION_KEY] == true if session.key?(SESSION_KEY)

      user_signed_in? && !current_content_filter.hides_eighteen?
    end

    def persist_catalog_include_eighteen(value)
      session[SESSION_KEY] = value
    end
  end
end
