# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Raids
    class DigestCopyTest < ActiveSupport::TestCase
      include RaidHelpers

      test 'open raid line links to the studio pokemons tab' do
        boss = create_raid_boss
        EnsureCurrent.call

        copy = DigestCopy.call

        assert_includes copy, boss.name
        assert_includes copy, 'Зберіть команду і бийте боса разом'
        assert_includes copy, 'https://baka.in.ua/studio/pokemons'
      end
    end
  end
end
