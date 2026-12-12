# frozen_string_literal: true

module Readings
  # Splits one page of studio chapters into runs that share a volume, so each run gets a single heading.
  module ChapterVolumeGroupsHelper
    # Consecutive chapters with the same volume; the list sorts by volume, so each volume is one run.
    def chapter_volume_groups(chapters)
      chapters.chunk_while { |previous, current| chapter_volume_key(previous) == chapter_volume_key(current) }.to_a
    end

    # Headings only appear when at least one chapter on the page sits in a volume.
    def chapter_volume_headings?(chapters)
      chapters.any? { |chapter| chapter_volume_key(chapter) }
    end

    def chapter_volume_label(group)
      volume = chapter_volume_key(group.first)
      return 'Без тому' unless volume

      "Том #{Chapters::Formatting.format_decimal(volume)}"
    end

    private

    # Nil and zero both mean "no volume", as in the chapter list ordering.
    def chapter_volume_key(chapter)
      chapter.volume_number&.nonzero?
    end
  end
end
