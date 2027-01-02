# frozen_string_literal: true

module AiTranslationMarkers
  # Public lookup of which fiction+team pairs carry the assisted mark. Originals never mark.
  class Marks
    def self.marked?(fiction_id, scanlator_id)
      instance.marked?(fiction_id, scanlator_id)
    end

    def self.any_marked?(fiction_id)
      instance.any_marked?(fiction_id)
    end

    def self.assisted_ids(fiction_id)
      instance.assisted_ids(fiction_id)
    end

    def self.instance
      Library::RequestMemo.remember(:ai_translation_marks) { new }
    end
    private_class_method :instance

    def initialize
      @assisted = {}
      @loaded_ids = Set.new
    end

    def marked?(fiction_id, scanlator_id)
      assisted_ids(fiction_id).include?(scanlator_id.to_i)
    end

    def any_marked?(fiction_id)
      assisted_ids(fiction_id).any?
    end

    def preload(fiction_ids)
      missing = Array(fiction_ids).map(&:to_i).uniq - @loaded_ids.to_a
      return if missing.empty?

      load_fictions(missing)
    end

    def assisted_ids(fiction_id)
      preload([fiction_id])
      @assisted[fiction_id.to_i] || Set.new
    end

    private

    def load_fictions(fiction_ids)
      @loaded_ids.merge(fiction_ids)
      fiction_ids.each { |id| @assisted[id] = Set.new }
      FictionScanlator.where(fiction_id: fiction_ids, ai_assist: 'assisted')
                      .includes(fiction: :genres)
                      .find_each { |pair| remember_if_marked(pair) }
    end

    def remember_if_marked(pair)
      return unless Pair.new(pair).marked?

      @assisted[pair.fiction_id] << pair.scanlator_id
    end
  end
end
