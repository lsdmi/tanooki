# frozen_string_literal: true

module Fictions
  # Closing navigation tiles on the fictions index (writings / storage / calendar).
  module IndexNavigationHubHelper
    GUEST_WRITINGS_BUTTON_LABEL = 'Увійти та почати писати'
    SIGNED_IN_WRITINGS_BUTTON_LABEL = 'Писальня'
    HUB_CARD_KEYS = %i[writings storage calendar].freeze

    HUB_CARD_BASE = {
      writings: {
        description: 'Завантажуй власну роботу чи переклад — історії, ранобе чи фанфіки.'
      },
      storage: {
        description: 'Усі твори в єдинім сховку. Поділяйте за жанром, статусом та популярністю.',
        button_label: 'Сховище'
      },
      calendar: {
        description: 'Пильнуйте за появою нових розділів, аби не пропустити ані єдиної крихти дивного гомону.',
        button_label: 'Календар'
      }
    }.freeze

    def fiction_index_navigation_hub_cards
      HUB_CARD_KEYS.map { |key| hub_card_for(key) }
    end

    private

    def hub_card_for(key)
      card = HUB_CARD_BASE.fetch(key)

      {
        description: card.fetch(:description),
        href: hub_card_href(key),
        button_label: hub_card_button_label(key, card)
      }
    end

    def hub_card_href(key)
      case key
      when :writings then user_signed_in? ? studio_index_path(tab: 'writings') : new_user_session_path
      when :storage then alphabetical_fictions_path
      when :calendar then calendar_fictions_path
      end
    end

    def hub_card_button_label(key, card)
      return card.fetch(:button_label) unless key == :writings

      user_signed_in? ? SIGNED_IN_WRITINGS_BUTTON_LABEL : GUEST_WRITINGS_BUTTON_LABEL
    end
  end
end
