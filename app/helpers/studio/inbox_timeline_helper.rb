# frozen_string_literal: true

module Studio
  # Date labels for the Studio inbox timeline: a week range heading and the day rail beside each entry.
  module InboxTimelineHelper
    def inbox_week_label(week_start)
      week_end = week_start + 6
      start_part = week_start.month == week_end.month ? week_start.day.to_s : l(week_start, format: '%-d %B')
      separator = week_start.month == week_end.month ? '–' : ' – '
      end_part = week_end.year == Date.current.year ? l(week_end, format: '%-d %B') : l(week_end, format: :long)
      "#{start_part}#{separator}#{end_part}"
    end

    def inbox_rail_month(date)
      l(date, format: '%b').delete('.')
    end
  end
end
