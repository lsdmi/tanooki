# frozen_string_literal: true

module TelegramDigests
  # Tuesday and Thursday digest: fictions created since the previous post → @bakaInUa.
  class Fictions
    # Telegram caps messages at 4096 characters; cap how many fictions we list.
    DIGEST_LIMIT = 5
    POST_HOUR = 14
    POST_WDAYS = [2, 4].freeze # Tuesday, Thursday (Date#wday: Sunday is 0)

    def self.call
      new.call
    end

    def call
      return unless Rails.env.production?
      return unless fictions.any?

      Sender.call(text_message)
    end

    def text_message
      ActionController::Base.helpers.sanitize(
        "📚 <i><b>Нові веб-романи на <a href=\"#{index_path}\">Баці</a></b> 📚 \n\n" \
        "#{digest_fictions} \n\n" \
        "✨ <b>Підтримайте нас на <a href=\"https://www.buymeacoffee.com/bakainua\">buymeacoffee</a>!</b></i> ✨ \n\n "
      )
    end

    private

    def formatted_genres(genre)
      genre.name.downcase.gsub(/[\s,!-]+/, '_').gsub(/_$/, '')
    end

    def index_path
      Rails.application.routes.url_helpers.fictions_url(host: ApplicationHelper::PRODUCTION_URL)
    end

    # [previous post, this post): consecutive windows tile, so nothing is skipped or posted twice.
    def window
      current_slot = latest_slot_at_or_before(Time.current)
      previous_slot = latest_slot_at_or_before(current_slot - 1.second)
      previous_slot...current_slot
    end

    def latest_slot_at_or_before(time)
      (0..7).filter_map do |days_back|
        day = time.to_date - days_back
        slot = day.in_time_zone.change(hour: POST_HOUR)
        slot if POST_WDAYS.include?(day.wday) && slot <= time
      end.max
    end

    def fictions
      Fiction.digest_window(window)
    end

    def digest_fictions
      fictions.limit(DIGEST_LIMIT).map do |fiction|
        fiction_details = "📖 <b><a href=\"#{route(fiction)}\">#{fiction.title}</a></b>"
        tags = digest_hashtags(fiction)
        tags.present? ? "#{fiction_details} #{tags}" : fiction_details
      end.join("\n\n")
    end

    def digest_hashtags(fiction)
      [
        content_rating_hashtag(fiction),
        *fiction.genres.first(5).map { |genre| "##{formatted_genres(genre)}" }
      ].compact.join(', ')
    end

    def content_rating_hashtag(fiction)
      label = fiction.content_rating_label
      return unless label

      "##{label}"
    end

    def route(fiction)
      Rails.application.routes.url_helpers.fiction_url(fiction, host: ApplicationHelper::PRODUCTION_URL)
    end
  end
end
