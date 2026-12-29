# frozen_string_literal: true

module Scanlators
  # Teams, memberships, and chapter links for merge tests.
  module MergeFixture
    def build_team(slug, title: slug)
      scanlator = Scanlator.new(title:, slug:, description: 'Команда перекладу')
      scanlator.save!(validate: false)
      scanlator
    end

    def add_member(scanlator, user)
      ScanlatorUser.create!(scanlator:, user:)
    end

    def link_fiction(scanlator, fiction)
      FictionScanlator.create!(scanlator:, fiction:)
    end

    def link_chapter(scanlator, chapter)
      ChapterScanlator.create!(scanlator:, chapter:)
    end

    def link_post(scanlator, chapter)
      ScanlatorChapterPost.create!(scanlator:, chapter:, posted_at: Time.current)
    end

    def attach_art(scanlator)
      attach_image(scanlator, :avatar, 'scanlator_avatar.webp')
      attach_image(scanlator, :banner, 'scanlator_banner.webp')
      scanlator.save!(validate: false)
    end

    def attach_image(scanlator, name, filename)
      scanlator.public_send(name).attach(
        io: Rails.root.join('app/assets/images', filename).open,
        filename:,
        content_type: 'image/webp'
      )
    end

    def build_chapter(fiction, slug, number)
      chapter = Chapter.new(
        slug:, title: 'Розділ', number:, fiction:, published_at: 1.hour.ago,
        user: users(:user_one), status: 'published'
      )
      chapter.save!(validate: false)
      chapter
    end
  end
end
