# frozen_string_literal: true

# A whole-fiction EPUB is one shared file per (fiction, fingerprint): fiction_id marks it, user_id stays empty.
# built_at is when the file was generated, shown to readers as the version date.
class AddFictionAndBuiltAtToEpubExportRequests < ActiveRecord::Migration[8.1]
  def change
    add_column :epub_export_requests, :fiction_id, :bigint, after: :user_id
    add_column :epub_export_requests, :built_at, :datetime, after: :processing_step
    add_index :epub_export_requests, %i[fiction_id content_fingerprint],
              name: 'index_epub_export_requests_on_fiction_and_fingerprint'
  end
end
