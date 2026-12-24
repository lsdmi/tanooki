# frozen_string_literal: true

module Pokemons
  # Species sprite with reserved width and height. Lazy unless the caller asks otherwise.
  class SpriteComponent < ViewComponent::Base
    include Attachments::PublicUrlHelper

    def initialize(pokemon:, alt: nil, shiny: false, **options)
      super()
      @pokemon = pokemon
      @alt = alt.nil? ? pokemon.name : alt
      @shiny = shiny
      @options = options.dup
    end

    def render?
      pokemon.sprite.attached?
    end

    def call
      image = sprite_image
      shiny ? sparkle_frame(image) : image
    end

    private

    attr_reader :pokemon, :alt, :shiny, :options

    def sprite_image
      width, height = pokemon.sprite.blob.metadata.values_at('width', 'height')
      image_tag(attached_image_url(pokemon.sprite), alt:, width:, height:,
                                                    loading: options.delete(:loading) || :lazy,
                                                    decoding: :async, class: sprite_classes, **options)
    end

    def sprite_classes
      [options.delete(:class), ('pokemon-shiny' if shiny)].compact.join(' ').presence
    end

    def sparkle_frame(image)
      tag.span(class: 'pokemon-shiny-sparkle inline-flex max-h-full max-w-full items-center justify-center') do
        image
      end
    end
  end
end
