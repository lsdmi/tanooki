# frozen_string_literal: true

module Books
  # HTML table of contents in the spine (after the title page).
  class EpubContentsPage
    def self.generate(chapters:, chapter_hrefs:, volume_hrefs: {})
      new(chapters, chapter_hrefs, volume_hrefs).generate
    end

    def initialize(chapters, chapter_hrefs, volume_hrefs)
      @chapters = Array(chapters)
      @chapter_hrefs = chapter_hrefs
      @volume_hrefs = EpubToc.normalize_volume_hrefs(volume_hrefs)
    end

    def generate
      title = I18n.t('books.epub.toc_title')
      EpubFrontMatterHtml.document(
        title:,
        body_class: 'epub-contents',
        inner: "#{EpubFrontMatterHtml.heading(ERB::Util.html_escape(title))}\n#{nav}"
      )
    end

    private

    def nav
      %(<nav class="contents-nav" epub:type="toc">#{nav_list}</nav>)
    end

    def nav_list
      nested? ? nested_list : flat_list
    end

    def nested?
      EpubToc.nested?(@chapters)
    end

    def flat_list
      %(<ol>#{@chapters.map { |chapter| chapter_item(chapter) }.join}</ol>)
    end

    def nested_list
      chunks = @chapters.chunk { |chapter| EpubToc.volume_key(chapter.volume_number) }.map do |volume, group|
        volume ? volume_item(volume, group) : group.map { |chapter| chapter_item(chapter) }.join
      end
      %(<ol>#{chunks.join}</ol>)
    end

    def volume_item(volume, group)
      href = package_href(@volume_hrefs.fetch(volume) { @chapter_hrefs.fetch(group.first.id) })
      label = ERB::Util.html_escape(EpubToc.volume_label(volume))
      children = group.map { |chapter| chapter_item(chapter) }.join
      %(<li><a class="contents-volume" href="#{href}">#{label}</a><ol>#{children}</ol></li>)
    end

    def chapter_item(chapter)
      href = package_href(@chapter_hrefs.fetch(chapter.id))
      text = ERB::Util.html_escape(EpubChapterHtml.title(chapter))
      %(<li><a class="contents-chapter" href="#{href}">#{text}</a></li>)
    end

    # Contents lives in text/, so package paths like text/chapter_1.xhtml must become chapter_1.xhtml.
    def package_href(href)
      ERB::Util.html_escape(href.to_s.delete_prefix('text/'))
    end
  end
end
