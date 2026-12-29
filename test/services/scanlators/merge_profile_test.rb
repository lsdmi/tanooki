# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class MergeProfileTest < ActiveSupport::TestCase
    include MergeFixture

    setup do
      @admin = users(:user_one)
      @source = build_team('profile-source')
      @target = build_team('profile-target')
    end

    test 'refuses to merge a team into itself' do
      error = assert_raises(ArgumentError) do
        Merge.call(source: @source, target: @source, admin: @admin)
      end

      assert_equal 'source and target must differ', error.message
    end

    test 'refuses a target that is not live' do
      @target.destroy!

      error = assert_raises(ArgumentError) do
        Merge.call(source: @source, target: Scanlator.with_deleted.find(@target.id), admin: @admin)
      end

      assert_equal 'target is not live', error.message
    end

    test 'refuses a source that was merged elsewhere' do
      other = build_team('profile-other')
      Merge.call(source: @source, target: other, admin: @admin)

      error = assert_raises(ArgumentError) do
        Merge.call(source: Scanlator.with_deleted.find(@source.id), target: @target, admin: @admin)
      end

      assert_equal 'source was merged elsewhere', error.message
    end

    test 'keeps the target title' do
      @target.update_columns(title: 'Жива назва')
      @source.update_columns(title: 'Стара назва')

      Merge.call(source: @source, target: @target, admin: @admin)

      assert_equal 'Жива назва', @target.reload.title
    end

    test 'keeps filled target profile fields' do
      @target.update_columns(description: 'Опис цілі', bank_url: 'https://send.monobank.ua/jar/keep')
      @source.update_columns(description: 'Опис джерела', bank_url: 'https://send.monobank.ua/jar/src')

      Merge.call(source: @source, target: @target, admin: @admin)

      @target.reload

      assert_equal 'Опис цілі', @target.description
      assert_equal 'https://send.monobank.ua/jar/keep', @target.bank_url
    end

    test 'copies missing avatar and banner from the source' do
      attach_art(@source)

      Merge.call(source: @source, target: @target, admin: @admin)

      assert_predicate @target.reload.avatar, :attached?
      assert_predicate @target.banner, :attached?
    end

    test 'does not call ScanlatorAssociationRemover' do
      called = false
      Fictions::ScanlatorAssociationRemover.stub(:new, ->(*) { called = true }) do
        Merge.call(source: @source, target: @target, admin: @admin)
      end

      assert_not called
    end
  end
end
