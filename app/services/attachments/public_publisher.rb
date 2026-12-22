# frozen_string_literal: true

module Attachments
  # Makes attached public images readable on the CDN. EPUB files and unattached blobs stay private.
  class PublicPublisher
    SOURCE_SERVICES = %w[digitalocean digitalocean_images].freeze
    PRIVATE_ATTACHMENTS = [%w[EpubExportRequest file]].freeze

    def initialize(assign_service: false, client: nil)
      @assign_service = assign_service
      @client = client
      @missing = 0
      @missing_mutex = Mutex.new
    end

    def publish!
      require 'aws-sdk-s3'

      keys = public_blobs.pluck(:key)
      @missing = 0
      publish_keys!(keys)
      assign_public_service! if assign_service
      { published: keys.size - @missing, missing: @missing }
    end

    def public_blobs
      ActiveStorage::Blob.where(service_name: SOURCE_SERVICES)
                         .where('content_type LIKE ?', 'image/%')
                         .where(id: ActiveStorage::Attachment.select(:blob_id))
                         .where.not(id: private_blob_ids)
    end

    def private_blobs
      ActiveStorage::Blob.where(id: private_blob_ids)
    end

    private

    attr_reader :assign_service, :client

    def private_blob_ids
      record_type, name = PRIVATE_ATTACHMENTS.first
      ActiveStorage::Attachment.where(record_type:, name:).select(:blob_id)
    end

    def publish_keys!(keys)
      return keys.each { |key| make_public!(key) } if keys.size < 20

      queue = Queue.new
      keys.each { |key| queue << key }
      errors = Queue.new
      workers = Array.new(8) { Thread.new { publish_queued_keys!(queue, errors) } }
      workers.each(&:join)
      raise errors.pop unless errors.empty?
    end

    def publish_queued_keys!(queue, errors)
      loop { make_public!(queue.pop(true)) }
    rescue ThreadError
      nil
    rescue StandardError => e
      errors << e
    end

    def make_public!(key)
      s3_client.put_object_acl(
        bucket: PlatformConfig::Storage::BUCKET,
        key:,
        acl: 'public-read'
      )
    rescue Aws::S3::Errors::NoSuchKey, Aws::S3::Errors::NotFound
      @missing_mutex.synchronize { @missing += 1 }
    end

    def assign_public_service!
      service_name = Rails.configuration.x.public_images.service.to_s
      service = ActiveStorage::Blob.services.fetch(service_name)
      raise ArgumentError, "#{service_name} must be a public storage service" unless service.public?

      public_blobs.where.not(service_name:).update_all(service_name:)
    end

    def s3_client
      client || Aws::S3::Client.new(
        access_key_id: ENV.fetch('STORAGE_ACCESS_KEY'),
        secret_access_key: ENV.fetch('STORAGE_SECRET_KEY'),
        region: PlatformConfig::Storage::REGION,
        endpoint: PlatformConfig::Storage::ENDPOINT
      )
    end
  end
end
