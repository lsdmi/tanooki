# frozen_string_literal: true

module Chapters
  # Bottom reader grid: fiction anchor card and translator support card.
  module ReaderBottomHelper
    def fiction_reader_support?(fiction)
      fiction_support_scanlator(fiction).present?
    end

    def fiction_reader_support_url(fiction)
      fiction_support_scanlator(fiction)&.donation_url
    end

    def fiction_reader_support_label(fiction)
      t('chapters.reader_support_card.support', service: fiction_support_scanlator(fiction)&.donation_service)
    end

    def fiction_support_scanlator(fiction)
      fiction.scanlators.find(&:donation_url)
    end
  end
end
