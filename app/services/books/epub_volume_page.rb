# frozen_string_literal: true

module Books
  # Mini title page inserted before the first chapter of each volume.
  class EpubVolumePage
    def self.generate(volume_number)
      new(volume_number).generate
    end

    def self.href(volume_number)
      decimal = Chapters::Formatting.format_decimal(volume_number).to_s.tr('.', '-')
      "text/volume_#{decimal}.xhtml"
    end

    def initialize(volume_number)
      @volume_number = volume_number
    end

    def generate
      label = ERB::Util.html_escape(EpubToc.volume_label(@volume_number))
      EpubFrontMatterHtml.document(
        title: label,
        body_class: 'epub-volume',
        inner: EpubFrontMatterHtml.heading(label)
      )
    end
  end
end
