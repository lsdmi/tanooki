# frozen_string_literal: true

module Pokemons
  # Turbo frames that stay empty until their Studio section is open.
  module StudioPanesHelper
    def pokemon_lazy_frame(name, src:, loaded: false)
      opts = {
        class: 'block',
        data: { lazy_details_target: 'frame', lazy_src: src }
      }
      opts[:src] = src if loaded

      turbo_frame_tag(name, **opts) do
        tag.p(t('pokemons.dex.loading'), class: 'text-xs/4 text-fg-subtle')
      end
    end
  end
end
