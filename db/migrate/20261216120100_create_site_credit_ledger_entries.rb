# frozen_string_literal: true

# Append-only ledger for users.site_credits (PB-54).
class CreateSiteCreditLedgerEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :site_credit_ledger_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :delta, null: false
      t.string :reason, null: false
      t.references :reference, polymorphic: true, index: { name: 'index_site_credit_ledger_on_reference' }
      t.references :buymeacoffee_event, foreign_key: true
      t.timestamps
      t.index %i[user_id created_at], name: 'index_site_credit_ledger_on_user_and_created'
    end
  end
end
