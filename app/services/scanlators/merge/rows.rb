# frozen_string_literal: true

module Scanlators
  class Merge
    # Retargets join rows onto the surviving team and drops duplicates.
    class Rows
      Tally = Struct.new(:moved, :skipped) do
        def initialize
          super(0, 0)
        end
      end

      def initialize(source:, target:, report:)
        @source = source
        @target = target
        @report = report
      end

      def call
        raise Conflict, chapter_conflict_message if chapter_conflict?

        @report.skipped(:chapter_scanlators, **move_unique(ChapterScanlator, :chapter_id))
        @report.skipped(:fiction_scanlators, **move_unique(FictionScanlator, :fiction_id))
        @report.skipped(:scanlator_users, **move_unique(ScanlatorUser, :user_id))
        @report.skipped(:scanlator_chapter_posts, **move_unique(ScanlatorChapterPost, :chapter_id))
        move_contest_entries
        refresh_counts
      end

      private

      attr_reader :source, :target, :report

      def chapter_conflict?
        source_rows = chapter_keys(source)
        target_ids = target.chapters.pluck(:id).to_set
        target_numbers = chapter_keys(target).to_set { |fiction_id, _chapter_id, number| [fiction_id, number] }

        source_rows.any? do |fiction_id, chapter_id, number|
          next false if target_ids.include?(chapter_id)

          target_numbers.include?([fiction_id, number])
        end
      end

      def chapter_conflict_message
        'same chapter number already exists on the target team'
      end

      def chapter_keys(scanlator)
        scanlator.chapters.pluck(:fiction_id, :id, :number)
      end

      def move_unique(model, key)
        tally = Tally.new
        seen = model.where(scanlator_id: target.id).pluck(key)
        model.where(scanlator_id: source.id).find_each { |row| place(row, key, seen, tally) }
        { moved: tally.moved, skipped: tally.skipped }
      end

      def place(row, key, seen, tally)
        return skip(row, tally) if seen.include?(row.public_send(key))

        row.update!(scanlator_id: target.id)
        seen << row.public_send(key)
        tally.moved += 1
      end

      def skip(row, tally)
        row.destroy!
        tally.skipped += 1
      end

      def move_contest_entries
        moved = 0
        ContestEntry.where(scanlator_id: source.id).find_each do |entry|
          entry.update!(scanlator_id: target.id)
          moved += 1
        end
        report.skipped(:contest_entries, moved:, skipped: 0)
      end

      def refresh_counts
        [source, target].each do |scanlator|
          # Recount from the join tables: association.size would trust a counter that retargeting can leave stale.
          scanlator.fictions_count = FictionScanlator.where(scanlator_id: scanlator.id).count
          scanlator.members_count = ScanlatorUser.where(scanlator_id: scanlator.id).count
          scanlator.save!(validate: false)
        end
      end
    end
  end
end
