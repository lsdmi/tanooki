# frozen_string_literal: true

module Attachments
  # First-party CDN URLs for public image blobs. Private files stay on signed storage redirects.
  class PublicCdn
    def self.host
      Rails.configuration.x.public_images&.cdn_host.presence
    end

    def self.enabled?
      host.present?
    end

    def self.url_for(object)
      return unless enabled?

      blob = ready_blob(object)
      return unless blob&.service&.public?

      "#{host}/#{blob.key}"
    end

    def self.blob_redirect_url(blob, disposition: nil)
      url_for(blob) || blob.url(disposition:)
    end

    def self.representation_redirect_url(representation, disposition: nil)
      representation.processed
      blob_redirect_url(representation.image.blob, disposition:)
    end

    def self.rewrite_html(html)
      html = html.to_s
      return html unless enabled?

      rewritten = html
      legacy_hosts.each { |legacy| rewritten = rewritten.gsub(legacy, host) }
      rewritten
    end

    def self.legacy_hosts
      [PlatformConfig::LEGACY_ASSET_CDN_HOST].reject { |legacy| legacy == host }
    end

    def self.ready_blob(object)
      case object
      when nil then nil
      when ActiveStorage::Blob then object
      when ActiveStorage::Attachment then object.blob
      when ActiveStorage::Attached then object.blob if object.attached?
      else
        variant_blob(object) || attached_blob(object)
      end
    end
    private_class_method :ready_blob

    def self.variant_blob(object)
      return unless object.respond_to?(:image) && object.respond_to?(:processed)

      object.image&.blob
    end
    private_class_method :variant_blob

    def self.attached_blob(object)
      object.blob if object.respond_to?(:blob)
    end
    private_class_method :attached_blob
  end
end
