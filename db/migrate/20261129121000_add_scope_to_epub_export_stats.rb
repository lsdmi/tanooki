# frozen_string_literal: true

# Whole-fiction builds are the heaviest the worker takes; scope keeps them apart from section builds in the stats.
class AddScopeToEpubExportStats < ActiveRecord::Migration[8.1]
  def change
    add_column :epub_export_stats, :scope, :string, null: false, default: 'section', after: :epub_export_request_id
  end
end
