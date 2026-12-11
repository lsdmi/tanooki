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

    def reader_outlined_button(href:, title: nil, **html_options, &)
      ui_button(as: :link, href: href, variant: :outline, full_width: true,
                html: reader_outlined_html(title: title, **html_options), &)
    end

    def reader_outlined_html(title:, **html_options)
      {
        title: title,
        class: reader_outlined_css_class(html_options[:class]),
        **html_options.except(:class)
      }
    end

    def reader_outlined_css_class(extra_class = nil)
      [
        'reader-outlined-btn', '!rounded-none', '!h-9', '!px-4', '!text-[11px]', '!font-medium', 'uppercase',
        'tracking-[0.12em]', '!border-line-strong/70', '!bg-transparent', '!text-fg', 'hover:!border-amber-500/60',
        'hover:!text-fg-brand', 'lg:w-auto', 'lg:max-w-full', extra_class
      ].compact.join(' ')
    end
  end
end
