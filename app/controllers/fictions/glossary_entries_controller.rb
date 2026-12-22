# frozen_string_literal: true

module Fictions
  # Per-fiction translation glossary CRUD for team members who may edit the work.
  class GlossaryEntriesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_fiction
    before_action :authorize_fiction
    before_action :set_entry, only: %i[update destroy]

    def index
      load_index
      @entry = FictionGlossaryEntry.new
    end

    def create
      @entry = @fiction.glossary_entries.build(entry_params)
      if @entry.save
        redirect_to fiction_glossary_entries_path(@fiction),
                    notice: t('fictions.glossary.notices.added')
      else
        load_index
        @open_add = true
        flash.now[:alert] = @entry.errors.full_messages.to_sentence
        render :index, status: :unprocessable_content
      end
    end

    def update
      if @entry.update(entry_params)
        redirect_to fiction_glossary_entries_path(@fiction),
                    notice: t('fictions.glossary.notices.updated')
      else
        render_update_failure
      end
    end

    def destroy
      @entry.destroy!
      redirect_to fiction_glossary_entries_path(@fiction),
                  notice: t('fictions.glossary.notices.removed')
    end

    private

    def render_update_failure
      @editing_entry_id = @entry.id
      load_index
      @failed_entry = @entry
      @entry = FictionGlossaryEntry.new
      flash.now[:alert] = @failed_entry.errors.full_messages.to_sentence
      render :index, status: :unprocessable_content
    end

    def load_index
      @entries = @fiction.glossary_entries.to_a
      @entries_count = @entries.size
    end

    def set_fiction
      @fiction = Fiction.friendly.find(params.expect(:fiction_id))
    end

    def set_entry
      @entry = @fiction.glossary_entries.find(params.expect(:id))
    end

    def authorize_fiction
      return redirect_to root_path unless Fictions::Authorization.new(current_user, @fiction).edit?
      return unless @fiction.license_frozen_for?(current_user)

      redirect_to reading_path(@fiction), alert: t('fictions.license.frozen')
    end

    def entry_params
      params.expect(fiction_glossary_entry: %i[source canonical note])
    end
  end
end
