# frozen_string_literal: true

module Library
  # Orders a shelf by update: the fiction whose newest chapter came out last leads. Fictions with no chapter date sink,
  # and equal dates keep the order of the reading history.
  module UpdateOrder
    module_function

    def call(readings)
      readings.each_with_index.sort_by { |reading, index| [-reading.fiction.last_chapter_at.to_f, index] }.map(&:first)
    end
  end
end
