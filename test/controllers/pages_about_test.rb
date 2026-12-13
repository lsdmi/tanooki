# frozen_string_literal: true

require 'test_helper'

class PagesAboutTest < ActionDispatch::IntegrationTest
  test 'about page links to friends page' do
    get about_url

    assert_select 'a[href=?]', friends_path, text: 'Друзі Баки'
  end

  test 'about page shows platform scale stats and closing CTAs' do
    get about_url

    assert_select 'dt', text: 'розділів'
    assert_select 'a[href=?]', fictions_path, text: 'Перейти до Сховища'
    assert_select 'a[href=?]', ExternalUrls.site_url, text: 'Наш Telegram'
  end

  test 'about page renders credentials copy' do
    get about_url

    assert_response :success
    assert_match StructuredData::SiteProfile::DESCRIPTION, response.body
    assert_match 'Досвід і спеціалізація', response.body
  end

  test 'about page includes AboutPage JSON-LD' do
    get about_url

    about_ld = json_ld_type_from_response('AboutPage')

    assert_equal 'Про Баку', about_ld['name']
    assert_predicate about_ld.dig('mainEntity', 'description'), :present?
  end

  private

  def json_ld_type_from_response(type)
    response.body.scan(%r{<script type="application/ld\+json">\s*(.*?)\s*</script>}m).filter_map do |(fragment)|
      parsed = JSON.parse(fragment)
      parsed if parsed['@type'] == type
    rescue JSON::ParserError
      nil
    end.first
  end
end
