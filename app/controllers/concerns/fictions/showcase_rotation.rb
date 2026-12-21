# frozen_string_literal: true

module Fictions
  # Session-backed catalog showcase rotation. POST keeps the work index out of the URL.
  module ShowcaseRotation
    extend ActiveSupport::Concern

    CATALOG_ACTIONS = %i[index showcase_next showcase_prev showcase_goto].freeze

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

    def showcase_goto
      pool = catalog_showcase_pool
      Fictions::ShowcaseCursor.jump_index!(session, params[:index], pool.size)
      respond_after_showcase_rotate(pool)
    end

    private

    def rotate_catalog_showcase(cursor_method)
      pool = catalog_showcase_pool
      Fictions::ShowcaseCursor.public_send(cursor_method, session, pool.size)
      respond_after_showcase_rotate(pool)
    end

    def respond_after_showcase_rotate(pool)
      return redirect_to(fictions_path) unless showcase_rotate_request?

      records = pool.to_a
      fiction = Fictions::IndexShowcase.pick(records, Fictions::ShowcaseCursor.index(session)).first
      return redirect_to(fictions_path) unless fiction

      render partial: 'fictions/showcase_rotate_payload',
             locals: { fiction:, slot: showcase_slot_for(records) },
             layout: false
    end

    def showcase_rotate_request?
      request.headers['X-Showcase-Rotate'].present?
    end

    def showcase_slot_for(records)
      return 0 if records.empty?

      Fictions::ShowcaseCursor.index(session) % records.size
    end

    def catalog_showcase_pool
      Fictions::IndexVariablesManager.showcase(filter: current_content_filter)
    end
  end
end
