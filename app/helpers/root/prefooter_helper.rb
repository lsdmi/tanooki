# frozen_string_literal: true

module Root
  # Homepage support links below «Популярні відео».
  module PrefooterHelper
    include ExternalUrls::UrlsHelper

    HOME_VIDEOS_GRID_PROMOS = %i[community buymeacoffee].freeze

    HOME_VIDEOS_GRID_PROMO_CARDS = {
      community: {
        banner_class: 'community-banner',
        button_label: 'Telegram-канал',
        button_icon: 'root/prefooter/promo/telegram_button_icon'
      },
      buymeacoffee: {
        banner_class: 'buymeacoffee-banner',
        button_label: 'Buy Me a Coffee',
        button_icon: 'root/prefooter/promo/buymeacoffee_button_icon'
      }
    }.freeze

    def home_videos_grid_promos
      HOME_VIDEOS_GRID_PROMOS
    end

    def home_videos_grid_promo_card(promo)
      config = HOME_VIDEOS_GRID_PROMO_CARDS.fetch(promo)
      href = promo == :community ? telegram_site_url : buymeacoffee_site_url

      config.merge(href:)
    end
  end
end
