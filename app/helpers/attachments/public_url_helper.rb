# frozen_string_literal: true

module Attachments
  # View URLs for public images: CDN when the blob is already public, otherwise the usual storage route.
  module PublicUrlHelper
    def attached_image_url(object)
      Attachments::PublicCdn.url_for(object) || url_for(object)
    end

    def absolute_attached_image_url(object)
      Attachments::PublicCdn.url_for(object) || rails_blob_url(object, only_path: false, **public_url_options)
    end

    private

    def public_url_options
      Rails.application.config.action_mailer.default_url_options.symbolize_keys
    end
  end
end
