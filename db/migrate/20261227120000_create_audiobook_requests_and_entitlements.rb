# frozen_string_literal: true

# Credit requests for a fiction voice-over, and the listener unlock that an entitlement writes.
class CreateAudiobookRequestsAndEntitlements < ActiveRecord::Migration[8.1]
  def change
    create_table :audiobook_requests, charset: 'utf8mb4', collation: 'utf8mb4_general_ci' do |t|
      t.references :user, null: false, foreign_key: true
      t.references :fiction, null: false, foreign_key: { on_delete: :cascade }
      t.string :status, null: false, default: 'pending', limit: 16
      t.timestamps
    end
    add_index :audiobook_requests, %i[user_id fiction_id]
    add_index :audiobook_requests, :status

    create_table :audiobook_entitlements, charset: 'utf8mb4', collation: 'utf8mb4_general_ci' do |t|
      t.references :user, null: false, foreign_key: true
      t.references :chapter, null: false, foreign_key: { on_delete: :cascade }
      t.timestamps
    end
    add_index :audiobook_entitlements, %i[user_id chapter_id], unique: true
  end
end
