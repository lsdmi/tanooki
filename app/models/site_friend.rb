# frozen_string_literal: true

SiteFriend = Data.define(:name, :url, :description, :section)

# Partner sites and communities linked from the /friends page.
class SiteFriend
  Section = Data.define(:id, :title, :tagline)

  SECTIONS = [
    Section.new(
      id: :watch,
      title: 'Перегляд',
      tagline: 'Платформи для перегляду аніме онлайн'
    ),
    Section.new(
      id: :manga,
      title: 'Манґа',
      tagline: 'Переклади українською'
    ),
    Section.new(
      id: :anime_voice,
      title: 'Аніме',
      tagline: 'Озвучення українською'
    ),
    Section.new(
      id: :support,
      title: 'Підтримка',
      tagline: 'ЗСУ та захисники України'
    )
  ].freeze

  LIST = [
    new(
      name: 'Mikai',
      url: 'https://mikai.me',
      description: 'Український аніме-проєкт для перегляду онлайн.',
      section: :watch
    ),
    new(
      name: 'PPMUA',
      url: 'https://t.me/PPMUa',
      description: 'Команда перекладів манґи українською.',
      section: :manga
    ),
    new(
      name: 'Повернись живим',
      url: 'https://savelife.in.ua/donate/',
      description: 'Благодійний фонд для армії та медицини.',
      section: :support
    ),
    new(
      name: 'Спільнота Стерненка',
      url: 'https://www.sternenkofund.org/',
      description: 'Дрони та обладнання для підрозділів Сил оборони.',
      section: :support
    ),
    new(
      name: 'Фонд Сергія Притули',
      url: 'https://prytulafoundation.org/donation',
      description: 'Техніка, звʼязок і транспорт для українського війська.',
      section: :support
    ),
    new(
      name: 'Госпітальєри',
      url: 'https://www.hospitallers.life/',
      description: 'Медичний добровольчий батальйон на передовій.',
      section: :support
    )
  ].freeze

  # Host shown under the name, e.g. "mikai.me" or "t.me/PPMUa" without the "www." prefix.
  def domain
    uri = URI.parse(url)
    host = uri.host.to_s.delete_prefix('www.')
    uri.path.to_s.in?(['', '/']) ? host : "#{host}#{uri.path}"
  end

  def self.all
    LIST
  end

  def self.sections
    SECTIONS.filter_map do |section|
      friends = LIST.select { |friend| friend.section == section.id }
      next if friends.empty?

      { section:, friends: }
    end
  end
end
