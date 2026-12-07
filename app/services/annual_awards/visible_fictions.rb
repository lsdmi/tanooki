# frozen_string_literal: true

module AnnualAwards
  # Fictions an award may name: not merged, not license-hidden, not deleted. 18+ fictions stay in the ranking for
  # everyone. The page blurs their covers for viewers who have not acknowledged adult content, as contests do.
  module VisibleFictions
    def self.relation
      Fiction.where(merged_into_id: nil, chapters_hidden_at: nil)
    end
  end
end
