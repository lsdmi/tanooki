# frozen_string_literal: true

module Ui
  # Standing book: spine, cover face, page block, and a contact shadow.
  class BookObjectComponent < ViewComponent::Base
    def initialize(cover_class:, href: nil, **options)
      super()
      @cover_class = cover_class
      @href = href
      assign_flags(options)
    end

    def object_class
      [
        'book-object relative flex items-stretch origin-left',
        (fit ? 'book-object-fit w-auto shrink-0' : 'w-full'),
        'transition-transform duration-[320ms] ease-[cubic-bezier(0.22,1,0.36,1)] motion-reduce:transition-none',
        book_padding_class,
        ('book-object-slim' if slim),
        ('book-object-flush h-full' if flush)
      ].compact.join(' ')
    end

    def face_class
      [
        'book-object-cover',
        ('h-full' if flush),
        cover_class
      ].compact.join(' ')
    end

    private

    attr_reader :cover_class, :href, :slim, :fit, :flush, :tag, :options

    def assign_flags(options)
      @slim = options.delete(:slim) || false
      @fit = options.delete(:fit) || false
      @flush = options.delete(:flush) || false
      @tag = options.delete(:tag) || :div
      @options = options
    end

    def book_padding_class
      return 'pb-0' if flush
      return 'pb-[0.48rem]' if slim

      'pb-[0.7rem]'
    end
  end
end
