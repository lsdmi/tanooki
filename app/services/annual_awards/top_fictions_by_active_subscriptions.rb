# frozen_string_literal: true

module AnnualAwards
  # Fictions ranked by active reading subscriptions opened in the period (`reading_progresses`, status active).
  # `created_in` narrows the candidates to fictions created in that range (the new-fictions list).
  # Ties go to the older fiction, then to the lower id, so the order is stable.
  class TopFictionsByActiveSubscriptions
    LIMIT = 5
    Entry = Data.define(:fiction, :subscriptions)

    def initialize(period:, limit: LIMIT, created_in: nil)
      @period = period
      @limit = limit
      @created_in = created_in
    end

    def call
      entries.sort_by { |entry| [-entry.subscriptions, entry.fiction.created_at, entry.fiction.id] }.first(@limit)
    end

    private

    def entries
      fictions = candidates.where(id: counts.keys).index_by(&:id)
      counts.filter_map { |id, count| Entry.new(fictions[id], count) if fictions[id] }
    end

    def candidates
      scope = VisibleFictions.relation
      @created_in ? scope.where(created_at: @created_in) : scope
    end

    def counts
      @counts ||= ReadingProgress.where(status: :active, created_at: @period.range).group(:fiction_id).count
    end
  end
end
