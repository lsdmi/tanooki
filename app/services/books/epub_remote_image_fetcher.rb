# frozen_string_literal: true

require 'net/http'

module Books
  # Downloads a remote http(s) image for EPUB packaging, with hard size and time limits.
  class EpubRemoteImageFetcher
    TIMEOUT_SECONDS = 5
    MAX_BYTES = 2.megabytes
    USER_AGENT = 'BakaEpubBuilder/1.0'

    def self.fetch(url)
      new(url).fetch
    end

    def initialize(url)
      @url = url.to_s
    end

    def fetch
      uri = parse_http_uri
      return [nil, nil] unless uri

      bytes_from(get(uri))
    rescue StandardError => e
      Rails.logger.warn("[EPUB] remote image fetch failed: #{e.class}: #{e.message}")
      [nil, nil]
    end

    private

    def parse_http_uri
      uri = URI.parse(@url)
      uri if uri.is_a?(URI::HTTP) && uri.host.present?
    rescue URI::InvalidURIError
      nil
    end

    def bytes_from(response)
      return [nil, nil] unless response.is_a?(Net::HTTPSuccess)

      body = response.body.to_s
      return [nil, nil] if body.bytesize.zero? || body.bytesize > MAX_BYTES

      media_type = response['content-type'].to_s.split(';', 2).first.to_s.downcase
      return [nil, nil] unless media_type.start_with?('image/')

      optimize_bytes(body, media_type)
    end

    def get(uri, limit = 3)
      raise ArgumentError, 'too many redirects' if limit <= 0

      response = http_get(uri)
      return get(URI.join(uri, response['location']), limit - 1) if redirect?(response)

      response
    end

    def redirect?(response)
      response.is_a?(Net::HTTPRedirection) && response['location'].present?
    end

    def http_get(uri)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'
      http.open_timeout = TIMEOUT_SECONDS
      http.read_timeout = TIMEOUT_SECONDS
      http.max_retries = 0

      request = Net::HTTP::Get.new(uri)
      request['User-Agent'] = USER_AGENT
      http.request(request)
    end

    def optimize_bytes(body, media_type)
      Tempfile.create(['epub_remote', EpubDataUriImageOptimizer.tempfile_extension(media_type)]) do |file|
        file.binmode
        file.write(body)
        file.close
        EpubDataUriImageOptimizer.optimize_file(file.path, media_type)
      end
    end
  end
end
