# frozen_string_literal: true

module Fictions
  module Covers
    # Removes an extra cover. Its image goes with it through the attachment's purge.
    class Destroy
      def self.call(cover) = cover.destroy!
    end
  end
end
