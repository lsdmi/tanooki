# frozen_string_literal: true

module Fictions
  # Permits and normalizes fiction catalog URL filters for queries and Pagy links.
  class ListFilters
    KEYS = %i[genre tags author only_new longreads evening top_rated finished licensed include_eighteen].freeze
    # `genre` is one id, `tags` a list of slugs, `author` a string; every other key is a flag written as `1`.
    FLAG_KEYS = (KEYS - %i[genre tags author]).freeze
    # Read for one release after the rename; never written into query/pagy hashes.
    LEGACY_INCLUDE_EIGHTEEN_KEY = :adult_content
    PERMIT_KEYS = (KEYS - %i[tags] + [LEGACY_INCLUDE_EIGHTEEN_KEY, :page]).freeze
    MAX_TAGS = 5
    # FictionTags::Normalizer.slug output: lowercase latin words joined by single hyphens.
    TAG_SLUG = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/

    class << self
      def permit_for_query(controller_params)
        new(controller_params).to_query_hash
      end

      def permit_for_pagy(controller_params)
        new(controller_params).to_pagy_hash
      end

      def include_eighteen?(controller_params)
        new(controller_params).include_eighteen?
      end

      def include_eighteen_param_specified?(controller_params)
        new(controller_params).include_eighteen_param_specified?
      end
    end

    def initialize(controller_params)
      @permitted = controller_params.permit(*PERMIT_KEYS, tags: [])
    end

    def include_eighteen_param_specified?
      param_key?(:include_eighteen) || param_key?(LEGACY_INCLUDE_EIGHTEEN_KEY)
    end

    def include_eighteen?
      truthy?(normalized[:include_eighteen])
    end

    def to_query_hash
      query = normalized.slice(*KEYS).except(:tags, :author).to_h
      query[:tags] = tag_slugs if tag_slugs.any?
      author = normalized_author
      query[:author] = author if author.present?
      query
    end

    def to_pagy_hash
      {}.tap do |h|
        genre = normalized[:genre].to_s
        h[:genre] = genre if genre.match?(/\A\d+\z/)
        h[:tags] = tag_slugs if tag_slugs.any?
        h[:author] = normalized_author if normalized_author.present?
        append_flag_params!(h)
      end
    end

    private

    def append_flag_params!(hash)
      FLAG_KEYS.each { |key| hash[key] = '1' if truthy?(normalized[key]) }
    end

    def normalized
      @normalized ||= begin
        attrs = @permitted.to_h.symbolize_keys
        if attrs[:include_eighteen].nil? && !attrs[LEGACY_INCLUDE_EIGHTEEN_KEY].nil?
          attrs[:include_eighteen] = attrs[LEGACY_INCLUDE_EIGHTEEN_KEY]
        end
        attrs.except(LEGACY_INCLUDE_EIGHTEEN_KEY)
      end
    end

    def normalized_author
      normalized[:author].to_s.strip.presence
    end

    def tag_slugs
      @tag_slugs ||= Array(normalized[:tags]).filter_map { |slug| slug.to_s.strip.downcase.presence }
                                             .grep(TAG_SLUG)
                                             .uniq
                                             .first(MAX_TAGS)
    end

    def param_key?(key)
      @permitted.key?(key) || @permitted.key?(key.to_s)
    end

    def truthy?(value)
      ActiveModel::Type::Boolean.new.cast(value) == true
    end
  end
end
