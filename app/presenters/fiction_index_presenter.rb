# frozen_string_literal: true

# View-model for the fictions index carousels and sections.
class FictionIndexPresenter
  def initialize(filter: ContentFilters::Preference.open, showcase_index: 0, user: nil)
    @filter = filter
    @showcase_index = showcase_index
    @user = user
  end

  def popular_novelty
    @popular_novelty ||= Fictions::IndexVariablesManager.popular_novelty(filter: @filter)
  end

  def most_reads
    @most_reads ||= Fictions::IndexVariablesManager.most_reads(filter: @filter)
  end

  def originals
    @originals ||= Fictions::IndexVariablesManager.originals(filter: @filter)
  end

  def fanfictions
    @fanfictions ||= Fictions::IndexVariablesManager.fanfictions(filter: @filter)
  end

  def genre_spotlight
    @genre_spotlight ||= Fictions::IndexVariablesManager.genre_spotlight(filter: @filter)
  end

  def latest_updates
    @latest_updates ||= Fictions::IndexVariablesManager.latest_updates(filter: @filter)
  end

  def latest_update_chapters
    @latest_update_chapters ||= Fictions::LatestReleasedChapters.for_fiction_ids(latest_updates.map(&:id))
  end

  def showcase_pool
    @showcase_pool ||= Fictions::IndexVariablesManager.showcase(filter: @filter).to_a
  end

  def showcase
    @showcase ||= Fictions::IndexShowcase.pick(showcase_pool, @showcase_index)
  end

  def showcase_rotatable?
    showcase_pool.size > 1
  end

  def showcase_slot
    size = showcase_pool.size
    return 0 if size.zero?

    @showcase_index.to_i % size
  end

  def continue_readings
    @continue_readings ||= Fictions::IndexContinueReading.call(user: @user, filter: @filter)
  end
end
