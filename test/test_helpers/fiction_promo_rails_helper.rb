# frozen_string_literal: true

# Fixtures often lack last_chapter_at; popular/showcase rails need live ∪ finished.
module FictionPromoRailsHelper
  def refresh_fictions_for_promo_rails
    Fiction.find_each do |fiction|
      fiction.update_columns(
        chapter_count: [fiction.chapter_count, 1].max,
        last_chapter_at: 1.day.ago,
        completed_at: nil,
        paused_at: nil
      )
    end
    Fictions::IndexCachedLists.expire!
  end
end
