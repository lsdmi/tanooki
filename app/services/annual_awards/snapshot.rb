# frozen_string_literal: true

module AnnualAwards
  # Freezes a closed year. Idempotent: the first call for a year stores it, later calls return the stored row.
  # Two requests racing on the same year both end up with the one row, thanks to the unique index on `year`.
  class Snapshot
    def self.take!(year:, now: Time.current)
      AnnualAwardSnapshot.find_by(year:) || create_for!(year:, now:)
    end

    def self.create_for!(year:, now:)
      raise ArgumentError, "year #{year} is not closed" unless Period.new(year:).closed?(now:)

      payload = Payload.build(Report.new(year:, now:).call)
      AnnualAwardSnapshot.create!(year:, payload:)
    rescue ActiveRecord::RecordNotUnique
      AnnualAwardSnapshot.find_by!(year:)
    end
    private_class_method :create_for!
  end
end
