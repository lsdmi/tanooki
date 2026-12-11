# frozen_string_literal: true

require 'test_helper'

module Publications
  class BodyHelperTest < ActionView::TestCase
    tests BodyHelper

    test 'drops trailing empty nbsp blocks after the last paragraph' do
      publication = Struct.new(:description).new(
        '<p>Перший абзац</p><p>Останній абзац</p><div>&nbsp;</div><div>&nbsp;</div><p><br></p>'
      )

      html = view.publication_body_html(publication)
      paragraphs = Nokogiri::HTML5.fragment(html).css('p').map(&:text)

      assert_not_includes html, '&nbsp;'
      assert_equal ['Перший абзац', 'Останній абзац'], paragraphs
    end

    test 'drops empty blocks nested in wrapper divs at the end' do
      publication = Struct.new(:description).new(
        '<div><div><p>Останній абзац</p></div></div><div><figure></figure></div><div><div>&nbsp;</div></div>'
      )

      html = view.publication_body_html(publication)

      assert_not_includes html, '&nbsp;'
      assert_not_includes html, '<figure'
      assert_equal ['Останній абзац'], Nokogiri::HTML5.fragment(html).css('p').map(&:text)
    end

    test 'keeps an image in trailing block' do
      publication = Struct.new(:description).new('<p>Текст</p><div><img src="/x.png"></div>')

      html = view.publication_body_html(publication)

      assert_includes html, '<img'
    end

    test 'returns empty buffer when description is blank' do
      publication = Struct.new(:description).new(nil)

      assert_predicate view.publication_body_html(publication), :blank?
    end
  end
end
