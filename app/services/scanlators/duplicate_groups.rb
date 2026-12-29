# frozen_string_literal: true

module Scanlators
  # Live teams that share a normalized title. Blank titles and pairs an admin marked as different teams are ignored.
  class DuplicateGroups
    HEADER = %w[group id slug title members fictions chapters uuid created].freeze

    # One team inside a duplicate group, with the fields the report and the admin list print.
    class Row
      attr_reader :scanlator, :members, :fictions, :chapters

      delegate :id, :slug, :title, to: :scanlator

      def initialize(scanlator, members:, fictions:, chapters:)
        @scanlator = scanlator
        @members = members
        @fictions = fictions
        @chapters = chapters
      end

      def uuid? = slug.to_s.match?(ClaimCleanSlug::UUID_SUFFIX)
      def created_on = scanlator.created_at.to_date

      def tsv_fields
        [id, slug, title, members, fictions, chapters, uuid? ? 'yes' : 'no', created_on]
      end
    end

    # Disjoint-set so a dismissed pair can drop out of a larger same-title group.
    class UnionFind
      def initialize(ids)
        @parent = ids.index_with { |id| id }
      end

      def union(left, right)
        left_root = find(left)
        right_root = find(right)
        @parent[right_root] = left_root unless left_root == right_root
      end

      def find(id)
        id = @parent[id] while @parent[id] != id
        id
      end
    end

    def self.find(ids)
      wanted = Array(ids).map(&:to_i).uniq.sort
      return if wanted.size < 2

      new.call.find { |rows| rows.map(&:id).sort == wanted }
    end

    def call
      teams = Scanlator.all.to_a
      @dismissed = ScanlatorDuplicateDismissal.pairs
      counts = counts_for(teams.map(&:id))
      group_teams(teams).map { |group| rows_for(group, counts) }.sort_by { |rows| group_sort_key(rows) }
    end

    def to_tsv
      groups = call
      warn "scanlators=#{Scanlator.count} groups=#{groups.size} rows=#{groups.sum(&:size)}"
      lines = groups.flat_map.with_index(1) { |rows, index| rows.map { |row| tsv_line(index, row) } }
      ([HEADER.join("\t")] + lines).join("\n")
    end

    private

    def counts_for(ids)
      {
        members: ScanlatorUser.where(scanlator_id: ids).group(:scanlator_id).count,
        fictions: FictionScanlator.where(scanlator_id: ids).group(:scanlator_id).count,
        chapters: ReleasedChapterCounts.for(ids)
      }
    end

    def group_teams(teams)
      union_find = UnionFind.new(teams.map(&:id))
      link_shared_titles(teams, union_find)
      teams.group_by { |team| union_find.find(team.id) }.values.select { |group| group.size > 1 }
    end

    def link_shared_titles(teams, union_find)
      buckets = Hash.new { |hash, key| hash[key] = [] }
      teams.each do |team|
        key = NormalizeTitle.call(team.title)
        buckets[key] << team.id if key.present?
      end
      buckets.each_value { |ids| ids.uniq.combination(2) { |pair| link_pair(union_find, pair) } }
    end

    def link_pair(union_find, pair)
      return if @dismissed.include?(pair.minmax)

      union_find.union(*pair)
    end

    def rows_for(group, counts)
      group.map { |team| row_for(team, counts) }.sort_by { |row| row_sort_key(row) }
    end

    def row_for(team, counts)
      Row.new(
        team,
        members: counts[:members].fetch(team.id, 0),
        fictions: counts[:fictions].fetch(team.id, 0),
        chapters: counts[:chapters].fetch(team.id, 0)
      )
    end

    def group_sort_key(rows)
      [-rows.sum(&:chapters), rows.map(&:created_on).min, rows.map(&:slug).min]
    end

    def row_sort_key(row)
      [-row.chapters, -row.members, row.id]
    end

    def tsv_line(index, row)
      ([index] + row.tsv_fields).map { |value| value.to_s.gsub(/[\t\r\n]+/, ' ') }.join("\t")
    end
  end
end
