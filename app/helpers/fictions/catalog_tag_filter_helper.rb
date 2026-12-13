# frozen_string_literal: true

module Fictions
  # Tag part of the catalog filter: the slugs in the URL, the drawer options, and the chips above the results.
  module CatalogTagFilterHelper
    def catalog_tag_slugs
      Array(Fictions::ListFilters.permit_for_pagy(params)[:tags])
    end

    def catalog_tags_selected?
      catalog_tag_slugs.any?
    end

    def catalog_selected_tags
      @catalog_selected_tags ||= FictionTags::CatalogFacet.selected(catalog_tag_slugs, explicit: catalog_explicit_tags?)
    end

    def catalog_tag_options
      FictionTags::CatalogFacet.options(explicit: catalog_explicit_tags?)
    end

    # The reader selected a 18+ tag but has 18+ off: the tag is hidden, so say why instead of a bare empty list.
    def catalog_adult_tag_hidden?
      !catalog_explicit_tags? && FictionTags::CatalogFacet.selected(catalog_tag_slugs, explicit: true).any?
    end

    CATALOG_QUICK_FILTER_KEYS = %i[only_new longreads evening top_rated finished licensed].freeze

    def catalog_tag_path_without(slug)
      catalog_path_with(tags: (catalog_tag_slugs - [slug]).presence)
    end

    def catalog_popular_genres(limit: 12)
      Rails.cache.fetch(['catalog_popular_genres', limit], expires_in: 1.hour) do
        Genre.joins(:fiction_genres)
             .group(:id)
             .order(Arel.sql('COUNT(fiction_genres.id) DESC'), :name)
             .limit(limit)
             .to_a
      end
    end

    def catalog_active_filter_chips
      chips = []
      append_search_chip!(chips)
      append_author_chip!(chips)
      append_genre_chip!(chips)
      append_tag_chips!(chips)
      append_quick_filter_chips!(chips)
      append_eighteen_chip!(chips)
      chips
    end

    private

    def append_search_chip!(chips)
      query = params[:q].to_s.strip
      return if query.blank?

      chips << {
        label: "«#{query.truncate(40)}»",
        href: catalog_path_with(q: nil),
        remove_label: t('fiction_lists.filters.remove_tag', name: query)
      }
    end

    def append_author_chip!(chips)
      author = params[:author].to_s.strip
      return if author.blank?

      chips << {
        label: t('fiction_lists.filters.author', name: author.truncate(40)),
        href: catalog_path_with(author: nil),
        remove_label: t('fiction_lists.filters.remove_tag', name: author)
      }
    end

    def append_genre_chip!(chips)
      genre_id = params[:genre].to_i
      return unless genre_id.positive?

      genre = Genre.find_by(id: genre_id)
      return unless genre

      chips << {
        label: genre.name,
        href: catalog_path_with(genre: nil),
        remove_label: t('fiction_lists.filters.remove_tag', name: genre.name)
      }
    end

    def append_tag_chips!(chips)
      catalog_selected_tags.each do |tag|
        chips << {
          label: "##{tag.name}",
          href: catalog_tag_path_without(tag.slug),
          remove_label: t('fiction_lists.filters.remove_tag', name: tag.name)
        }
      end
    end

    def append_quick_filter_chips!(chips)
      CATALOG_QUICK_FILTER_KEYS.each do |key|
        next unless ActiveModel::Type::Boolean.new.cast(params[key])

        label = t("fiction_lists.filters.#{key}")
        chips << {
          label: label,
          href: catalog_path_with(key => nil),
          remove_label: t('fiction_lists.filters.remove_tag', name: label)
        }
      end
    end

    def append_eighteen_chip!(chips)
      return unless ActiveModel::Type::Boolean.new.cast(params[:include_eighteen])

      chips << {
        label: '18+',
        href: catalog_path_with(include_eighteen: nil, filters_applied: '1'),
        remove_label: t('fiction_lists.filters.remove_tag', name: '18+')
      }
    end
  end
end
