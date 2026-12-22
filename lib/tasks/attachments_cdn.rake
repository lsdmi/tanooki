# frozen_string_literal: true

namespace :attachments do
  desc 'Make attached public images readable. ASSIGN_SERVICE=1 also moves them onto the public image service.'
  task publish_images: :environment do
    require 'aws-sdk-s3'

    assign_service = ENV['ASSIGN_SERVICE'] == '1'
    result = Attachments::PublicPublisher.new(assign_service:).publish!
    puts "Published #{result[:published]} image objects"
    puts "Skipped #{result[:missing]} missing objects" if result[:missing].positive?
    puts 'Moved image blobs onto the public image service' if assign_service
  end
end
