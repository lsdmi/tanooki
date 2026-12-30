# frozen_string_literal: true

module AdsFree
  # Studio shop row states for the ads-free pass.
  module ShopHelper
    def ads_free_shop_membership?
      Access.membership?(current_user)
    end

    def ads_free_shop_pass?
      Access.pass_active?(current_user)
    end

    def ads_free_shop_status(credits)
      return t('studio.shop.items.ads_free.included') if ads_free_shop_membership?

      if ads_free_shop_pass?
        return t('studio.shop.items.ads_free.active_until',
                 date: l(current_user.ads_free_until, format: :short))
      end
      return t('studio.shop.items.ads_free.price') if credits.positive?

      t('studio.shop.items.ads_free.need_credit')
    end

    def ads_free_shop_cta(credits)
      return if ads_free_shop_membership?
      return t('studio.shop.items.ads_free.cta_extend') if ads_free_shop_pass? && credits.positive?
      return t('studio.shop.items.ads_free.cta') if credits.positive?

      t('studio.shop.items.ads_free.cta_need_credits')
    end
  end
end
