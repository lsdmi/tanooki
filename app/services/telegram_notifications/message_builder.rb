# frozen_string_literal: true

module TelegramNotifications
  # The daily digest of one link: what the reader has not read since the last digest, one line per fiction, newest
  # fiction first. Muted fictions and chapters that are no longer live are left out, like on /library.
  class MessageBuilder
    FICTION_LIMIT = 10
    TITLE_LIMIT = 80
    SUPPORT_URL = 'https://www.buymeacoffee.com/bakainua'

    def initialize(link)
      @link = link
    end

    delegate :empty?, to: :rows

    # The newest notification the digest covers, including the fictions cut off by FICTION_LIMIT.
    def last_notification_id
      scope.maximum('notifications.id')
    end

    def text
      [header, '', *lines, '', footer].join("\n")
    end

    def reply_markup
      button = Telegram::Bot::Types::InlineKeyboardButton.new(text: I18n.t('telegram_notifications.digest.button'),
                                                              url: library_url)
      Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: [[button]])
    end

    private

    attr_reader :link

    def scope
      @scope ||= Notifications::UnreadByFiction.new(link.user).after(link.last_notification_id)
                                               .where.not(fiction_id: link.user.notification_mutes.select(:fiction_id))
    end

    def rows
      @rows ||= scope.group('notifications.fiction_id').order(Arel.sql('MAX(notifications.id) DESC'))
                     .limit(FICTION_LIMIT)
                     .pluck('notifications.fiction_id', Arel.sql('COUNT(*)'))
    end

    def fictions
      @fictions ||= Fiction.where(id: rows.map(&:first)).index_by(&:id)
    end

    def lines
      lines = rows.map { |fiction_id, count| line(fictions.fetch(fiction_id), count) }
      hidden = scope.distinct.count('notifications.fiction_id') - rows.size
      lines += ['', I18n.t('telegram_notifications.digest.more', count: hidden, url: library_url)] if hidden.positive?
      lines
    end

    def header
      "📚 <b>#{intro}</b>"
    end

    def footer
      I18n.t('telegram_notifications.digest.footer', url: SUPPORT_URL)
    end

    def intro
      today = I18n.l(Time.zone.today, format: '%-d %B', locale: :uk)
      chapters = I18n.t('telegram_notifications.digest.chapters', count: scope.count)
      fictions = I18n.t('telegram_notifications.digest.fictions',
                        count: scope.distinct.count('notifications.fiction_id'))
      I18n.t('telegram_notifications.digest.intro', date: today, chapters:, fictions:)
    end

    def line(fiction, count)
      title = ERB::Util.html_escape(fiction.title.squish.truncate(TITLE_LIMIT))
      url = url_helpers.fiction_url(fiction, host: ApplicationHelper::PRODUCTION_URL)

      chapters = I18n.t('telegram_notifications.digest.chapters', count:)
      "📖 <a href=\"#{url}\"><b>#{title}</b></a> — #{chapters}"
    end

    def library_url
      url_helpers.library_url(host: ApplicationHelper::PRODUCTION_URL)
    end

    def url_helpers
      Rails.application.routes.url_helpers
    end
  end
end
