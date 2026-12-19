# frozen_string_literal: true

module Fictions
  # Session-backed catalog showcase rotation. POST keeps the work index out of the URL.
  module ShowcaseRotation
    extend ActiveSupport::Concern

    CATALOG_ACTIONS = %i[index showcase_next showcase_prev].freeze

    included do
      before_action :authenticate_user!,
                    except: CATALOG_ACTIONS + %i[show details] +
                            self::CHAPTER_LIST_ACTIONS + self::GUEST_SHOW_ACTIONS
    end

    def showcase_next
      rotate_catalog_showcase(:advance_index!)
    end

    def showcase_prev
      rotate_catalog_showcase(:retreat_index!)
    end

    private

    def rotate_catalog_showcase(cursor_method)
      pool = Fictions::IndexVariablesManager.showcase(filter: current_content_filter)
      Fictions::ShowcaseCursor.public_send(cursor_method, session, pool.size)
      redirect_to fictions_path
    end
  end
end
