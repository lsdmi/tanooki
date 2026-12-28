# frozen_string_literal: true

# One TTS file per chapter. The site stores and serves the file; it does not generate audio.
class CreateChapterAudios < ActiveRecord::Migration[8.1]
  def change
    create_table :chapter_audios, charset: 'utf8mb4', collation: 'utf8mb4_general_ci' do |t|
      t.references :chapter, null: false, foreign_key: { on_delete: :cascade }, index: { unique: true }
      t.string :status, null: false, default: 'pending', limit: 16
      t.string :voice
      t.string :provider
      t.string :content_digest, limit: 64
      t.integer :char_count
      t.integer :duration_seconds
      t.text :error_message
      t.datetime :generated_at
      t.timestamps
    end
  end
end
