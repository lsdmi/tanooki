# frozen_string_literal: true

# The /translate community page was removed: GA4 showed no traffic (0 views in 28 days, 16 in 90).
# Rolling back recreates the empty tables and indexes; the request and vote data is not restored.
class DropTranslationRequests < ActiveRecord::Migration[8.1]
  def up
    drop_table :translation_request_votes, if_exists: true
    drop_table :translation_requests, if_exists: true
  end

  def down
    create_table :translation_requests, charset: 'utf8mb4', collation: 'utf8mb4_0900_ai_ci' do |t|
      t.bigint :user_id, null: false
      t.bigint :scanlator_id
      t.string :title, null: false
      t.string :author
      t.string :source_url
      t.text :notes
      t.integer :votes_count, default: 0, null: false
      t.timestamps null: false
      t.index :created_at
      t.index :scanlator_id
      t.index :user_id
      t.index :votes_count
    end
    add_foreign_key :translation_requests, :scanlators
    add_foreign_key :translation_requests, :users, on_delete: :cascade

    create_table :translation_request_votes, charset: 'utf8mb4', collation: 'utf8mb4_0900_ai_ci' do |t|
      t.bigint :user_id, null: false
      t.bigint :translation_request_id, null: false
      t.timestamps null: false
      t.index :translation_request_id
      t.index %i[user_id translation_request_id], unique: true, name: 'index_tr_votes_on_user_and_request'
      t.index :user_id
    end
    add_foreign_key :translation_request_votes, :translation_requests, on_delete: :cascade
    add_foreign_key :translation_request_votes, :users, on_delete: :cascade
  end
end
