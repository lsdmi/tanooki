# frozen_string_literal: true

# Showcase lettering file and whether the banner-plus-lettering kit is complete.
module FictionShowcaseKit
  extend ActiveSupport::Concern

  included do
    has_one_attached :lettering, service: Rails.configuration.x.public_images.service
  end

  def showcase_kit_ready?
    banner.attached? && lettering.attached?
  end
end
