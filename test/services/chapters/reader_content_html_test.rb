# frozen_string_literal: true

require 'test_helper'

module Chapters
  class ReaderContentHtmlTest < ActiveSupport::TestCase
    test 'normalize replaces nbsp entities and unicode nbsp with regular spaces' do
      html = '<p>Демонів-&nbsp;солдатів,&nbsp;які&nbsp;намагалися</p>'

      assert_equal '<p>Демонів- солдатів, які намагалися</p>', ReaderContentHtml.normalize(html)
    end

    test 'normalize handles numeric nbsp entities' do
      html = '<p>one&#160;two&#xA0;three</p>'

      assert_equal '<p>one two three</p>', ReaderContentHtml.normalize(html)
    end

    test 'render returns normalized chapter content' do
      chapter = chapters(:one)
      chapter.content = '<p>word&nbsp;word</p>'

      assert_includes ReaderContentHtml.render(chapter), 'word word'
      assert_not_includes ReaderContentHtml.render(chapter), '&nbsp;'
    end

    test 'render keeps a paragraph spacer that was only a non-breaking space' do
      chapter = chapters(:one)
      chapter.content = '<div>one</div><div>&nbsp;</div><div>two</div>'
      children = Nokogiri::HTML5.fragment(ReaderContentHtml.render(chapter)).element_children

      assert_equal 'br', children[1].at_css('br')&.name
      assert_not_includes children[1].text, "\u00A0"
    end

    test 'render tags resume blocks' do
      chapter = chapters(:one)
      chapter.content = '<p>one</p><p>two</p>'

      assert_equal 2, Nokogiri::HTML5.fragment(ReaderContentHtml.render(chapter)).css('p[data-rp-i]').size
    end

    test 'render turns a stored text color into an explanation note' do
      chapter = chapters(:one)
      chapter.content = '<p><span style="color:#95a5a6;">примітка</span></p>'

      html = ReaderContentHtml.render(chapter)

      assert_includes html, '<span class="explanation">примітка</span>'
      assert_not_includes html, 'color:'
    end

    test 'render keeps html safe after adding an explanation note' do
      chapter = chapters(:one)
      chapter.content = '<p><span style="color:#95a5a6;">примітка</span></p>'

      assert_predicate ReaderContentHtml.render(chapter), :html_safe?
    end

    test 'render rewrites chapter images onto the first-party CDN' do
      chapter = chapters(:one)
      chapter.content = %(<p><img src="#{PlatformConfig::LEGACY_ASSET_CDN_HOST}/abc123"></p>)
      config = Rails.configuration.x.public_images
      previous = config.cdn_host
      config.cdn_host = 'https://cdn.baka.test'

      html = ReaderContentHtml.render(chapter)

      assert_includes html, 'https://cdn.baka.test/abc123'
      assert_not_includes html, PlatformConfig::LEGACY_ASSET_CDN_HOST
      assert_predicate html, :html_safe?
    ensure
      config.cdn_host = previous
    end

    test 'digest changes when chapter content changes' do
      chapter = chapters(:one)
      chapter.content = '<p>one</p><p>two</p>'
      digest = ReaderContentHtml.new(chapter).digest
      chapter.content = '<p>one</p><p>two, edited</p>'

      assert_not_equal digest, ReaderContentHtml.new(chapter).digest
    end
  end
end
