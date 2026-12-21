# frozen_string_literal: true

require 'test_helper'

class FictionListQuickRowTest < ActionDispatch::IntegrationTest
  test 'quick filters and genres share one scrolling row' do
    get alphabetical_fictions_url

    assert_select '[aria-label="Добірки"]'
    assert_select '[aria-label="Жанри"]'
    assert_select 'header h1', text: 'Сховище Баки'
  end
end
