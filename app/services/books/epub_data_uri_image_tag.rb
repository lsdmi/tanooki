# frozen_string_literal: true

module Books
  # Parses one <img> tag and swaps an inline data URI, stored chapter image, or remote https
  # image for an EPUB manifest asset.
  class EpubDataUriImageTag
    TransformContext = Data.define(:html, :tag_start, :tag_end, :book, :chapter_key, :index, :export_request_id)

    def self.transform_range(html, tag_start, tag_end, **options)
      context = TransformContext.new(
        html,
        tag_start,
        tag_end,
        options.fetch(:book),
        options.fetch(:chapter_key),
        options.fetch(:index),
        options[:export_request_id]
      )
      new(context).transform_range
    end

    def self.transform(tag, book:, chapter_key:, index:, export_request_id: nil)
      context = TransformContext.new(tag, 0, tag.length - 1, book, chapter_key, index, export_request_id)
      new(context).transform_range
    end

    def initialize(context)
      @context = context
    end

    def transform_range
      bounds = EpubDataUriImageSrc.bounds(@context.html, @context.tag_start, @context.tag_end)
      return ['', false] if bounds.nil? || empty_src?(bounds)

      replace_image(*bounds)
    end

    private

    def replace_image(value_start, value_end)
      source = image_source(value_start, value_end)
      return [tag_markup, false] unless source

      EpubExportProgress.update!(@context.export_request_id, "#{@context.chapter_key} image #{@context.index}")
      binary, extension = optimize(source, value_start, value_end)
      return [missing_image_markup(value_start, value_end), false] if binary.blank?

      attach_image(binary, extension, value_start, value_end)
    end

    def image_source(value_start, value_end)
      return :data_uri if data_uri_at?(value_start, value_end)

      url = @context.html[value_start...value_end]
      blob = Chapters::Images.blob_for_url(url)
      return blob if blob
      return :remote if remote_http?(url)

      nil
    end

    def optimize(source, value_start, value_end)
      case source
      when :data_uri
        EpubDataUriImageOptimizer.optimize_data_uri_in_html(@context.html, value_start, value_end)
      when :remote
        EpubRemoteImageFetcher.fetch(@context.html[value_start...value_end])
      else
        EpubDataUriImageOptimizer.optimize_attachment(source)
      end
    end

    def attach_image(binary, extension, value_start, value_end)
      href = "images/#{@context.chapter_key}_#{@context.index}.#{extension}"
      EpubManifestOnly.add!(@context.book, href, content: StringIO.new(binary))
      GC.start(full_mark: false)

      prefix = @context.html[@context.tag_start...value_start]
      suffix = @context.html[value_end..@context.tag_end]
      ["#{prefix}../#{href}#{suffix}", true]
    end

    def tag_markup
      @context.html[@context.tag_start..@context.tag_end]
    end

    def missing_image_markup(value_start, value_end)
      url = @context.html[value_start...value_end]
      alt = tag_markup[/\balt=(["'])(.*?)\1/i, 2]
      label = alt.present? ? ERB::Util.html_escape(alt) : I18n.t('books.epub.missing_image_label')
      # span (not p): img often sits inside a paragraph; a nested <p> fails EPUBCheck.
      return %(<span class="epub-missing-image">[#{label}]</span>) unless remote_http?(url)

      href = ERB::Util.html_escape(url)
      %(<span class="epub-missing-image">[<a href="#{href}">#{label}</a>]</span>)
    end

    def empty_src?(bounds)
      value_start, value_end = bounds
      @context.html[value_start...value_end].blank?
    end

    def remote_http?(url)
      uri = URI.parse(url)
      uri.is_a?(URI::HTTP) && uri.host.present?
    rescue URI::InvalidURIError
      false
    end

    def data_uri_at?(value_start, value_end)
      return false unless @context.html[value_start, 5] == 'data:'

      base64_idx = @context.html.index('base64,', value_start)
      base64_idx && base64_idx <= value_end
    end
  end
end
