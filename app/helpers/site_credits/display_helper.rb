# frozen_string_literal: true

module SiteCredits
  # Display helpers for Baka credits (balance copy, UAH orientation).
  module DisplayHelper
    def site_credits_uah_per_credit
      SiteCredits::Rates::UAH_PER_CREDIT
    end

    def site_credits_rate_blurb
      t('site_credits.rate_blurb', uah: site_credits_uah_per_credit)
    end

    def site_credits_uah_equivalent(count)
      t('site_credits.uah_equivalent', uah: count.to_i * site_credits_uah_per_credit)
    end

    def site_credits_balance_label(count)
      t('site_credits.balance', count: count.to_i)
    end
  end
end
