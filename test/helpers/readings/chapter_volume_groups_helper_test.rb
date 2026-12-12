# frozen_string_literal: true

require 'test_helper'

module Readings
  class ChapterVolumeGroupsHelperTest < ActionView::TestCase
    include ChapterVolumeGroupsHelper

    Row = Struct.new(:number, :volume_number)

    test 'groups consecutive chapters by volume and treats nil and zero as no volume' do
      chapters = [Row.new(3, 2), Row.new(2, 2), Row.new(1, 1), Row.new(9, nil), Row.new(8, 0)]

      groups = chapter_volume_groups(chapters)

      pairs = groups.first.map { |row| [row.number, row.volume_number] }
      numbers = groups.drop(1).map { |group| group.map(&:number) }

      assert_equal [[3, 2], [2, 2]], pairs
      assert_equal [[1], [9, 8]], numbers
      assert_equal 3, groups.size
    end

    test 'labels volumes and the no-volume group' do
      groups = chapter_volume_groups([Row.new(1, 1.5), Row.new(2, nil)])

      assert_equal 'Том 1.5', chapter_volume_label(groups[0])
      assert_equal 'Без тому', chapter_volume_label(groups[1])
    end

    test 'headings appear only when some chapter sits in a volume' do
      assert chapter_volume_headings?([Row.new(1, nil), Row.new(2, 1)])
      assert_not chapter_volume_headings?([Row.new(1, nil), Row.new(2, 0)])
    end
  end
end
