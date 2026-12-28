# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class NarrationTextTest < ActiveSupport::TestCase
    setup do
      @chapter = chapters(:one)
    end

    test 'starts with the work title, reader credit, then the chapter' do
      @chapter.content = '<p>Перший абзац історії.</p>'
      blocks = NarrationText.call(@chapter).split("\n\n")

      assert_equal 'Test Fiction.', blocks[0]
      assert_equal 'Читає В’ячеслав Скорик для Баки.', blocks[1]
      assert_equal "#{@chapter.display_title}.", blocks[2]
    end

    test 'drops images and empty captions' do
      @chapter.content = <<~HTML
        <p>Текст лишається.</p>
        <figure><img src="/rails/active_storage/blobs/pic.jpg" alt="обкладинка"><figcaption></figcaption></figure>
        <p><img src="/pic.jpg"></p>
      HTML
      text = NarrationText.call(@chapter)

      assert_includes text, 'Текст лишається.'
      assert_not_includes text, 'обкладинка'
      assert_not_includes text, 'pic.jpg'
    end

    test 'drops translator notes and footnotes' do
      @chapter.content = <<~HTML
        <p>Герой увійшов до зали.</p>
        <p class="explanation">Примітка: це жарт перекладача.</p>
        <p><em>(1) Ще одна виноска.</em></p>
        <p>Далі йде діалог.</p>
      HTML
      text = NarrationText.call(@chapter)

      assert_includes text, 'Герой увійшов до зали.'
      assert_not_includes text, 'жарт перекладача'
      assert_not_includes text, 'Ще одна виноска'
    end

    test 'keeps colored story paragraphs and system windows' do
      @chapter.content = <<~HTML
        <p style="color: #1f497d;">Це був день від'їзду на турнір.</p>
        <p><span style="color: #3366ff;">[У вас є кілька непрочитаних повідомлень.]</span></p>
      HTML
      text = NarrationText.call(@chapter)

      assert_includes text, "Це був день від'їзду на турнір."
      assert_includes text, '[У вас є кілька непрочитаних повідомлень.]'
    end

    test 'drops a trailing translator note after a dash separator' do
      @chapter.content = '<p>Перше місце.<br>------<br><br>Прим. пер.: розділ поділили на частини.</p>'
      text = NarrationText.call(@chapter)

      assert_includes text, 'Перше місце.'
      assert_not_includes text, 'Прим. пер.'
      assert_not_includes text, '------'
    end

    test 'keeps dialogue' do
      @chapter.content = '<p>— Ти це бачив?</p><p>— Бачив.</p>'
      text = NarrationText.call(@chapter)

      assert_includes text, '— Ти це бачив?'
      assert_includes text, '— Бачив.'
    end

    test 'turns nbsp into regular spaces' do
      @chapter.content = '<p>слово&nbsp;слово</p>'

      assert_includes NarrationText.call(@chapter), 'слово слово'
      assert_not_includes NarrationText.call(@chapter), '&nbsp;'
    end

    test 'digest stays the same across two calls' do
      @chapter.content = '<p>Стабільний текст для дайджесту.</p>'

      digest = ContentDigest.call(NarrationText.call(@chapter))

      assert_equal digest, ContentDigest.call(NarrationText.call(@chapter))
    end

    test 'empty cleaned text is blank even with a title' do
      @chapter.content = '<p><img src="/pic.jpg"></p><p> </p>'

      assert_equal '', NarrationText.call(@chapter)
    end
  end
end
