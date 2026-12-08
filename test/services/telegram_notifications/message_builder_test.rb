# frozen_string_literal: true

require 'test_helper'

module TelegramNotifications
  class MessageBuilderTest < ActiveSupport::TestCase
    include NotificationReadersHelper
    include TelegramBotHelper

    setup do
      @reader = users(:user_two)
      @link = active_link(@reader)
    end

    test 'nothing unread means nothing to send' do
      assert_predicate MessageBuilder.new(@link), :empty?
    end

    test 'one line per fiction with the count and the first chapter' do
      create_notification(@reader, chapters(:one))
      create_notification(@reader, chapters(:two))
      text = MessageBuilder.new(@link).text

      assert_includes text, '2 нові розділи'
      assert_equal 1, text.scan('📖').size
    end

    test 'a single chapter has no range' do
      create_notification(@reader, chapters(:one))

      assert_includes MessageBuilder.new(@link).text, '— 1 новий розділ'
    end

    test 'the line links to the fiction and escapes its title' do
      fictions(:one).update_column(:title, 'Тест <b>&</b>')
      create_notification(@reader, chapters(:one))
      text = MessageBuilder.new(@link).text

      url = "https://baka.in.ua/fictions/#{fictions(:one).to_param}"

      assert_includes text, "<a href=\"#{url}\"><b>Тест &lt;b&gt;&amp;&lt;/b&gt;</b></a>"
    end

    test 'fictions beyond the limit are counted and left for the library' do
      stub_const(MessageBuilder, :FICTION_LIMIT, 1) do
        create_notification(@reader, chapters(:one))
        create_notification(@reader, chapters(:three))
        builder = MessageBuilder.new(@link)

        assert_equal 1, builder.text.scan('📖').size
        assert_includes builder.text, "\n\n…і ще 1 твір у <a href=\"https://baka.in.ua/library\"><b>читальні</b></a> 📚"
      end
    end

    test 'the library is linked only when fictions are left out' do
      create_notification(@reader, chapters(:one))
      text = MessageBuilder.new(@link).text

      assert_not_includes text, 'href="https://baka.in.ua/library"'
      assert_not_includes text, '/stop'
    end

    test 'the footer is a quote that thanks the reader and links the support page, in bold' do
      create_notification(@reader, chapters(:one))
      text = MessageBuilder.new(@link).text

      assert_includes text, "\n\n<blockquote><b>💛 Дякуємо, що читаєте з нами!</b>\n"
      assert_includes text, '<b>Підтримати проєкт: ' \
                            '<a href="https://www.buymeacoffee.com/bakainua">Buy Me a Coffee</a></b></blockquote>'
      assert text.end_with?('</blockquote>')
    end

    test 'the header carries today\'s date in Kyiv time' do
      create_notification(@reader, chapters(:one))
      today = I18n.l(Time.zone.today, format: '%-d %B', locale: :uk)

      assert_includes MessageBuilder.new(@link).text, "Сьогодні, #{today}, вийшло 1 новий розділ у 1 творі"
    end

    test 'the digest carries one button to the library' do
      create_notification(@reader, chapters(:one))
      button = MessageBuilder.new(@link).reply_markup.inline_keyboard.sole.sole

      assert_equal 'Читати далі', button.text
      assert_equal 'https://baka.in.ua/library', button.url
    end

    test 'read notifications are left out' do
      create_notification(@reader, chapters(:one), read: true)

      assert_predicate MessageBuilder.new(@link), :empty?
    end

    test 'what an earlier digest announced is not repeated' do
      old = create_notification(@reader, chapters(:one))
      @link.update!(last_notification_id: old.id)

      assert_predicate MessageBuilder.new(@link), :empty?
    end

    test 'a muted fiction is left out' do
      create_notification(@reader, chapters(:one))
      NotificationMute.create!(user: @reader, fiction: fictions(:one))

      assert_predicate MessageBuilder.new(@link), :empty?
    end

    test 'the last id covers every notification in the digest' do
      create_notification(@reader, chapters(:one))
      newest = create_notification(@reader, chapters(:two))

      assert_equal newest.id, MessageBuilder.new(@link).last_notification_id
    end

    test 'another reader notifications are not in the digest' do
      create_notification(users(:user_one), chapters(:one))

      assert_predicate MessageBuilder.new(@link), :empty?
    end
  end
end
