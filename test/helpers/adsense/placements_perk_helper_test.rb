# frozen_string_literal: true

require 'test_helper'

module Adsense
  class PlacementsPerkHelperTest < ActionView::TestCase
    include PlacementsHelper

    setup do
      @reader = users(:user_two)
      @reader.update!(buymeacoffee_tier: 'supporter', ads_free_until: nil)
      define_singleton_method(:adsense_allowed?) { false }
      define_singleton_method(:current_user) { @reader }
    end

    test 'development preview stays off for a perk holder' do
      Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
        assert_not adsense_slot_development_preview?
      end
    end

    test 'development slot render stays off for a perk holder' do
      Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
        assert_not adsense_slot_renderable?(:bookshelf)
      end
    end

    test 'development adblock check stays off for a perk holder' do
      Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
        assert_not_predicate self, :adsense_adblock_check?
      end
    end
  end
end
