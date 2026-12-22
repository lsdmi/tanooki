# frozen_string_literal: true

# One row per team+chapter after a release post (or a skip). Unique so a retry cannot double-post.
class CreateScanlatorChapterPosts < ActiveRecord::Migration[8.1]
  def change
    create_table :scanlator_chapter_posts, charset: 'utf8mb4', collation: 'utf8mb4_general_ci' do |t|
      t.references :scanlator, null: false, foreign_key: { on_delete: :cascade }
      t.references :chapter, null: false, foreign_key: { on_delete: :cascade }
      t.datetime :posted_at, null: false
      t.timestamps null: false
    end

    add_index :scanlator_chapter_posts, %i[scanlator_id chapter_id],
              unique: true,
              name: 'index_scanlator_chapter_posts_on_scanlator_and_chapter'
  end
end
