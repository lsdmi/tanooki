# frozen_string_literal: true

module Pokemons
  # Turbo frames for Studio Pokémon panes: +src+ only when that pane is the active one.
  module StudioPanesHelper
    def pokemon_pane_frame(name, src:, pane:, pane_id:, html_class: 'block')
      opts = {
        class: html_class,
        data: { tabs_target: 'lazyFrame', pane: pane_id, lazy_src: src }
      }
      opts[:src] = src if pane == pane_id

      turbo_frame_tag(name, **opts) do
        tag.p(t('pokemons.dex.loading'), class: 'text-xs/4 text-fg-subtle')
      end
    end
  end
end
