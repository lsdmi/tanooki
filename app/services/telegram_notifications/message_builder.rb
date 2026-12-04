# frozen_string_literal: true

module TelegramNotifications
  # The daily digest of one link: what the reader has not read since the last digest, one line per fiction, newest
  # fiction first. Muted fictions and chapters that are no longer live are left out, like on /library.
  class MessageBuilder
    FICTION_LIMIT = 15
    TITLE_LIMIT = 80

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

    private

    attr_reader :link

    def scope
      @scope ||= Notifications::UnreadByFiction.new(link.user).after(link.last_notification_id)
                                               .where.not(fiction_id: link.user.notification_mutes.select(:fiction_id))
    end

    def rows
      @rows ||= scope.group('notifications.fiction_id').order(Arel.sql('MAX(notifications.id) DESC'))
                     .limit(FICTION_LIMIT)
                     .pluck('notifications.fiction_id', Arel.sql('COUNT(*)'), Arel.sql('MIN(chapters.number)'))
    end

    def fictions
      @fictions ||= Fiction.where(id: rows.map(&:first)).index_by(&:id)
    end

    def lines
      lines = rows.map { |fiction_id, count, from| line(fictions.fetch(fiction_id), count, from) }
      hidden = scope.distinct.count('notifications.fiction_id') - rows.size
      lines << I18n.t('telegram_notifications.digest.more', count: hidden) if hidden.positive?
      lines
    end

    def header
      "📚 <b>#{I18n.t('telegram_notifications.digest.header')}</b>"
    end

    def footer
      I18n.t('telegram_notifications.digest.footer', url: url_helpers.library_url(host: ApplicationHelper::PRODUCTION_URL))
    end

    def line(fiction, count, from_number)
      title = ERB::Util.html_escape(fiction.title.squish.truncate(TITLE_LIMIT))
      url = url_helpers.fiction_url(fiction, host: ApplicationHelper::PRODUCTION_URL)

      "📖 <a href=\"#{url}\">#{title}</a> — #{chapters_text(count, from_number)}"
    end

    def chapters_text(count, from_number)
      chapters = I18n.t('telegram_notifications.digest.chapters', count:)
      return chapters if count < 2

      "#{chapters} #{I18n.t('telegram_notifications.digest.from', number: Chapters::Formatting.format_decimal(from_number))}"
    end

    def url_helpers
      Rails.application.routes.url_helpers
    end
  end
end
