# frozen_string_literal: true

module Pokemons
  # Server-side GA4 event buffer for Pokémon funnels. Controllers drain into JSON / Turbo /
  # a session stash so the next HTML paint can emit markers for pokemon_analytics.js.
  module Analytics
    SESSION_KEY = 'pokemon_analytics'

    # Per-request queue; Rails resets CurrentAttributes after each request or job.
    class Buffer < ActiveSupport::CurrentAttributes
      attribute :events
    end

    module_function

    def record(name, **params)
      Buffer.events ||= []
      Buffer.events << {
        'event' => name.to_s,
        'params' => params.transform_keys(&:to_s).transform_values { |value| as_param(value) }
      }
    end

    def drain
      events = Buffer.events || []
      Buffer.events = nil
      events
    end

    def stash!(session)
      pending = drain
      return if pending.empty?

      session[SESSION_KEY] = Array(session[SESSION_KEY]) + pending
    end

    def take!(session)
      Array(session.delete(SESSION_KEY))
    end

    def as_param(value)
      case value
      when Symbol then value.to_s
      when TrueClass, FalseClass, Numeric, NilClass, String then value
      else value.as_json
      end
    end
    private_class_method :as_param
  end
end
