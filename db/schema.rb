# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_31_100100) do
  create_table "action_text_rich_texts", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.text "body", size: :long
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "annual_award_snapshots", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.integer "year", null: false
    t.json "payload", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["year"], name: "index_annual_award_snapshots_on_year", unique: true
  end

  create_table "api_tokens", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.string "token_digest", null: false
    t.string "token_prefix", limit: 8, null: false
    t.json "scopes", null: false
    t.datetime "last_used_at"
    t.string "last_used_ip", limit: 45
    t.datetime "expires_at", null: false
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_api_tokens_on_token_digest", unique: true
    t.index ["user_id"], name: "index_api_tokens_on_user_id"
  end

  create_table "audiobook_entitlements", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "chapter_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_id"], name: "index_audiobook_entitlements_on_chapter_id"
    t.index ["user_id", "chapter_id"], name: "index_audiobook_entitlements_on_user_id_and_chapter_id", unique: true
    t.index ["user_id"], name: "index_audiobook_entitlements_on_user_id"
  end

  create_table "audiobook_requests", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "status", limit: 16, default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "fiction_id", null: false
    t.index ["fiction_id"], name: "index_audiobook_requests_on_fiction_id"
    t.index ["status"], name: "index_audiobook_requests_on_status"
    t.index ["user_id", "fiction_id"], name: "index_audiobook_requests_on_user_id_and_fiction_id"
    t.index ["user_id"], name: "index_audiobook_requests_on_user_id"
  end

  create_table "avatars", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "contest_id"
    t.index ["contest_id"], name: "index_avatars_on_contest_id"
  end

  create_table "bookshelf_fictions", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "bookshelf_id", null: false
    t.bigint "fiction_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["bookshelf_id", "fiction_id"], name: "index_bookshelf_fictions_on_bookshelf_id_and_fiction_id", unique: true
    t.index ["bookshelf_id"], name: "index_bookshelf_fictions_on_bookshelf_id"
    t.index ["fiction_id"], name: "index_bookshelf_fictions_on_fiction_id"
  end

  create_table "bookshelves", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "title", null: false
    t.text "description", null: false
    t.bigint "user_id", null: false
    t.integer "views", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_bookshelves_on_user_id"
  end

  create_table "buymeacoffee_events", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "external_event_id", null: false
    t.string "event_type", null: false
    t.string "supporter_email"
    t.integer "amount_cents", default: 0, null: false
    t.string "currency", default: "", null: false
    t.bigint "user_id"
    t.string "status", default: "ignored", null: false
    t.json "payload"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_event_id"], name: "index_buymeacoffee_events_on_external_event_id", unique: true
    t.index ["user_id"], name: "index_buymeacoffee_events_on_user_id"
  end

  create_table "candy_transactions", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "amount", null: false
    t.string "reason", limit: 64, null: false
    t.string "source_type", limit: 64
    t.bigint "source_id"
    t.datetime "created_at", null: false
    t.index ["source_type", "source_id"], name: "index_candy_transactions_on_source_type_and_source_id"
    t.index ["user_id", "created_at"], name: "index_candy_transactions_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_candy_transactions_on_user_id"
  end

  create_table "chapter_audios", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "chapter_id", null: false
    t.string "status", limit: 16, default: "pending", null: false
    t.string "voice"
    t.string "provider"
    t.string "content_digest", limit: 64
    t.integer "char_count"
    t.integer "duration_seconds"
    t.text "error_message"
    t.datetime "generated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_id"], name: "index_chapter_audios_on_chapter_id", unique: true
  end

  create_table "chapter_revisions", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "chapter_id", null: false
    t.string "title", null: false
    t.text "body", size: :long, null: false
    t.bigint "user_id", null: false
    t.bigint "api_token_id"
    t.bigint "oauth_application_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["api_token_id"], name: "index_chapter_revisions_on_api_token_id"
    t.index ["chapter_id", "created_at"], name: "index_chapter_revisions_on_chapter_id_and_created_at"
    t.index ["chapter_id"], name: "index_chapter_revisions_on_chapter_id"
    t.index ["oauth_application_id"], name: "index_chapter_revisions_on_oauth_application_id"
    t.index ["user_id"], name: "index_chapter_revisions_on_user_id"
  end

  create_table "chapter_scanlators", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "chapter_id", null: false
    t.bigint "scanlator_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_id"], name: "index_chapter_scanlators_on_chapter_id"
    t.index ["scanlator_id"], name: "index_chapter_scanlators_on_scanlator_id"
  end

  create_table "chapter_thanks", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "chapter_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_id"], name: "index_chapter_thanks_on_chapter_id"
    t.index ["user_id", "chapter_id"], name: "index_chapter_thanks_on_user_and_chapter", unique: true
  end

  create_table "chapters", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "slug", null: false
    t.bigint "fiction_id", null: false
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.decimal "number", precision: 9, scale: 2, null: false
    t.decimal "volume_number", precision: 9, scale: 1
    t.integer "comments_count", default: 0
    t.integer "thanks_count", default: 0, null: false
    t.integer "views", default: 0
    t.integer "body_bytes", default: 0, null: false
    t.string "excerpt", limit: 300
    t.string "status", limit: 16, default: "published", null: false
    t.datetime "published_at"
    t.datetime "notified_at"
    t.datetime "created_at", null: false
    t.string "created_via", limit: 16
    t.bigint "api_token_id"
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["api_token_id"], name: "index_chapters_on_api_token_id"
    t.index ["fiction_id", "deleted_at", "published_at"], name: "index_chapters_on_fiction_deleted_published"
    t.index ["fiction_id", "deleted_at", "status", "published_at"], name: "index_chapters_on_fiction_deleted_status_published"
    t.index ["fiction_id", "volume_number", "number"], name: "index_chapters_on_fiction_volume_number"
    t.index ["fiction_id"], name: "index_chapters_on_fiction_id"
    t.index ["published_at"], name: "index_chapters_on_published_at"
    t.index ["slug"], name: "index_chapters_on_slug", unique: true
    t.index ["user_id"], name: "index_chapters_on_user_id"
  end

  create_table "chat_messages", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.text "content", null: false
    t.string "room", default: "general", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_chat_messages_on_created_at"
    t.index ["room"], name: "index_chat_messages_on_room"
    t.index ["user_id"], name: "index_chat_messages_on_user_id"
  end

  create_table "comments", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "parent_id"
    t.bigint "commentable_id", null: false
    t.string "commentable_type", null: false
    t.text "content"
    t.boolean "spoiler", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["commentable_type", "commentable_id"], name: "index_comments_on_commentable"
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "contest_awards", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "contest_id", null: false
    t.bigint "contest_prize_id", null: false
    t.bigint "contest_entry_id", null: false
    t.datetime "awarded_at", null: false
    t.datetime "paid_at"
    t.string "payout_note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contest_entry_id", "contest_prize_id"], name: "index_contest_awards_on_entry_and_prize", unique: true
    t.index ["contest_entry_id"], name: "index_contest_awards_on_contest_entry_id"
    t.index ["contest_id", "contest_prize_id"], name: "index_contest_awards_on_contest_and_prize"
    t.index ["contest_id"], name: "index_contest_awards_on_contest_id"
    t.index ["contest_prize_id"], name: "index_contest_awards_on_contest_prize_id"
  end

  create_table "contest_entries", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "contest_id", null: false
    t.bigint "fiction_id"
    t.bigint "submitter_id"
    t.bigint "scanlator_id"
    t.string "legacy_title"
    t.string "legacy_author"
    t.string "legacy_url"
    t.string "status", limit: 16, default: "accepted", null: false
    t.string "status_reason"
    t.string "ai_usage", limit: 16, default: "none", null: false
    t.text "ai_note"
    t.datetime "rules_accepted_at"
    t.datetime "submitted_at", null: false
    t.datetime "reviewed_at"
    t.bigint "reviewed_by_id"
    t.json "locked_snapshot"
    t.json "reader_stats"
    t.decimal "jury_score", precision: 5, scale: 2
    t.json "jury_breakdown"
    t.text "jury_review"
    t.text "jury_private_review"
    t.decimal "reader_score", precision: 5, scale: 2
    t.decimal "final_score", precision: 5, scale: 2
    t.integer "final_rank"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contest_id", "fiction_id"], name: "index_contest_entries_on_contest_and_fiction", unique: true
    t.index ["contest_id", "status"], name: "index_contest_entries_on_contest_and_status"
    t.index ["contest_id"], name: "index_contest_entries_on_contest_id"
    t.index ["fiction_id"], name: "index_contest_entries_on_fiction_id"
    t.index ["reviewed_by_id"], name: "index_contest_entries_on_reviewed_by_id"
    t.index ["scanlator_id"], name: "index_contest_entries_on_scanlator_id"
    t.index ["submitter_id"], name: "index_contest_entries_on_submitter_id"
  end

  create_table "contest_entry_authors", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "contest_entry_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contest_entry_id", "user_id"], name: "index_contest_entry_authors_on_entry_and_user", unique: true
    t.index ["user_id"], name: "index_contest_entry_authors_on_user_id"
  end

  create_table "contest_jurors", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "contest_id", null: false
    t.bigint "user_id", null: false
    t.string "role", limit: 16, default: "member", null: false
    t.string "public_bio"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contest_id", "user_id"], name: "index_contest_jurors_on_contest_and_user", unique: true
    t.index ["user_id"], name: "index_contest_jurors_on_user_id"
  end

  create_table "contest_prizes", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "contest_id", null: false
    t.integer "position", default: 0, null: false
    t.string "title", null: false
    t.string "kind", limit: 16, default: "place", null: false
    t.integer "place"
    t.integer "cash_uah", default: 0, null: false
    t.integer "unlock_at_uah"
    t.string "perks"
    t.bigint "avatar_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["avatar_id"], name: "index_contest_prizes_on_avatar_id"
    t.index ["contest_id", "position"], name: "index_contest_prizes_on_contest_and_position"
    t.index ["contest_id"], name: "index_contest_prizes_on_contest_id"
  end

  create_table "contests", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "slug", null: false
    t.string "title", null: false
    t.string "tagline", limit: 160
    t.string "kind", limit: 16, default: "original", null: false
    t.string "preset_key", limit: 32
    t.integer "preset_version"
    t.bigint "source_contest_id"
    t.json "rules_snapshot"
    t.json "rule_changes", null: false
    t.integer "carryover_uah", default: 0, null: false
    t.json "report"
    t.datetime "report_generated_at"
    t.datetime "announced_at", null: false
    t.datetime "submissions_open_at", null: false
    t.datetime "submissions_close_at", null: false
    t.datetime "judging_close_at", null: false
    t.datetime "published_at"
    t.datetime "results_published_at"
    t.datetime "cancelled_at"
    t.string "cancel_reason"
    t.bigint "required_genre_id"
    t.boolean "requires_new_work", default: true, null: false
    t.integer "min_chapters"
    t.string "judged_chapters_scope", limit: 16, default: "until_close", null: false
    t.boolean "requires_completed", default: false, null: false
    t.integer "max_content_rating", default: 18, null: false
    t.integer "max_entries_per_user", default: 1, null: false
    t.integer "jury_weight", default: 60, null: false
    t.json "criteria", null: false
    t.integer "prize_pool_uah", default: 0, null: false
    t.integer "donations_uah", default: 0, null: false
    t.string "donation_url"
    t.json "sponsors", null: false
    t.json "announcements_sent", null: false
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["required_genre_id"], name: "index_contests_on_required_genre_id"
    t.index ["results_published_at"], name: "index_contests_on_results_published_at"
    t.index ["slug"], name: "index_contests_on_slug", unique: true
    t.index ["source_contest_id"], name: "index_contests_on_source_contest_id"
    t.index ["submissions_open_at"], name: "index_contests_on_submissions_open_at"
  end

  create_table "epub_export_requests", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "fiction_id"
    t.string "token", null: false
    t.integer "status", default: 0, null: false
    t.json "rich_text_ids", null: false
    t.string "volume_title"
    t.string "filename"
    t.string "content_fingerprint", limit: 64
    t.text "error_message"
    t.string "processing_step"
    t.datetime "built_at"
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_epub_export_requests_on_expires_at"
    t.index ["fiction_id", "content_fingerprint"], name: "index_epub_export_requests_on_fiction_and_fingerprint"
    t.index ["status"], name: "index_epub_export_requests_on_status"
    t.index ["token"], name: "index_epub_export_requests_on_token", unique: true
    t.index ["user_id", "content_fingerprint"], name: "index_epub_export_requests_on_user_id_and_fingerprint"
    t.index ["user_id"], name: "index_epub_export_requests_on_user_id"
  end

  create_table "epub_export_stats", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "epub_export_request_id", null: false
    t.string "scope", default: "section", null: false
    t.bigint "source_bytes", null: false
    t.bigint "user_id"
    t.bigint "epub_bytes"
    t.integer "chapters", null: false
    t.integer "rss_before_mb", null: false
    t.integer "rss_peak_mb", null: false
    t.integer "rss_after_mb", null: false
    t.float "seconds", null: false
    t.datetime "created_at", null: false
  end

  create_table "feature_requests", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "buymeacoffee_event_id"
    t.string "title", limit: 120, null: false
    t.text "description", null: false
    t.string "status", default: "submitted", null: false
    t.text "admin_note"
    t.datetime "decided_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["buymeacoffee_event_id"], name: "index_feature_requests_on_buymeacoffee_event_id"
    t.index ["user_id"], name: "index_feature_requests_on_user_id"
  end

  create_table "fiction_covers", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "fiction_id", null: false
    t.decimal "volume_number", precision: 9, scale: 1
    t.string "caption", limit: 80
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fiction_id", "volume_number"], name: "index_fiction_covers_on_fiction_and_volume", unique: true
  end

  create_table "fiction_duplicate_dismissals", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "fiction_id", null: false
    t.bigint "other_fiction_id", null: false
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fiction_id", "other_fiction_id"], name: "index_fiction_duplicate_dismissals_on_pair", unique: true
    t.index ["fiction_id"], name: "index_fiction_duplicate_dismissals_on_fiction_id"
    t.index ["other_fiction_id"], name: "index_fiction_duplicate_dismissals_on_other_fiction_id"
    t.index ["user_id"], name: "index_fiction_duplicate_dismissals_on_user_id"
    t.check_constraint "`fiction_id` < `other_fiction_id`", name: "fiction_duplicate_dismissals_ordered_pair"
  end

  create_table "fiction_genres", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "fiction_id"
    t.bigint "genre_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fiction_id"], name: "index_fiction_genres_on_fiction_id"
    t.index ["genre_id"], name: "index_fiction_genres_on_genre_id"
  end

  create_table "fiction_glossary_entries", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "fiction_id", null: false
    t.string "source", limit: 120, null: false
    t.string "canonical", limit: 120, null: false
    t.string "note", limit: 240
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fiction_id", "source"], name: "index_fiction_glossary_entries_on_fiction_and_source", unique: true
    t.index ["fiction_id"], name: "index_fiction_glossary_entries_on_fiction_id"
  end

  create_table "fiction_ratings", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "fiction_id", null: false
    t.integer "rating", limit: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fiction_id"], name: "index_fiction_ratings_on_fiction_id"
    t.index ["user_id", "fiction_id"], name: "index_fiction_ratings_on_user_and_fiction", unique: true
    t.index ["user_id"], name: "index_fiction_ratings_on_user_id"
    t.check_constraint "(`rating` >= 1) and (`rating` <= 5)", name: "check_rating_range"
  end

  create_table "fiction_reviews", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "comment_id", null: false
    t.bigint "user_id", null: false
    t.bigint "fiction_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["comment_id"], name: "index_fiction_reviews_on_comment_id", unique: true
    t.index ["fiction_id", "created_at"], name: "index_fiction_reviews_on_fiction_and_created_at"
    t.index ["user_id", "fiction_id"], name: "index_fiction_reviews_on_user_and_fiction", unique: true
  end

  create_table "fiction_scanlators", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "fiction_id", null: false
    t.bigint "scanlator_id", null: false
    t.string "ai_assist"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fiction_id", "scanlator_id"], name: "index_fiction_scanlators_on_fiction_id_and_scanlator_id", unique: true
    t.index ["fiction_id"], name: "index_fiction_scanlators_on_fiction_id"
    t.index ["scanlator_id"], name: "index_fiction_scanlators_on_scanlator_id"
  end

  create_table "fiction_tag_links", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "fiction_id", null: false
    t.bigint "fiction_tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fiction_id", "fiction_tag_id"], name: "index_fiction_tag_links_on_fiction_id_and_fiction_tag_id", unique: true
    t.index ["fiction_tag_id"], name: "index_fiction_tag_links_on_fiction_tag_id"
  end

  create_table "fiction_tags", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", limit: 40, null: false
    t.string "slug", null: false
    t.string "status", limit: 16, default: "active", null: false
    t.boolean "explicit", default: false, null: false
    t.integer "fictions_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_fiction_tags_on_name", unique: true
    t.index ["slug"], name: "index_fiction_tags_on_slug", unique: true
  end

  create_table "fictions", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "slug", null: false
    t.string "hikka_slug"
    t.string "title", null: false
    t.string "alternative_title"
    t.string "english_title"
    t.text "description", null: false
    t.text "short_description"
    t.integer "comments_count", default: 0
    t.integer "reviews_count", default: 0, null: false
    t.integer "views", default: 0
    t.string "author", null: false
    t.string "origin"
    t.integer "content_rating", default: 0, null: false
    t.integer "chapter_count", default: 0, null: false
    t.integer "expected_chapters"
    t.datetime "last_chapter_at"
    t.json "listing_nudge_dismissals"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "completed_at"
    t.datetime "paused_at"
    t.datetime "licensed_at"
    t.string "license_publisher", limit: 100
    t.string "license_url", limit: 500
    t.datetime "chapters_hidden_at"
    t.datetime "deleted_at"
    t.bigint "merged_into_id"
    t.index ["completed_at", "last_chapter_at"], name: "index_fictions_on_listing_progress"
    t.index ["content_rating"], name: "index_fictions_on_content_rating"
    t.index ["created_at"], name: "index_fictions_on_created_at"
    t.index ["hikka_slug"], name: "index_fictions_on_hikka_slug", unique: true
    t.index ["licensed_at"], name: "index_fictions_on_licensed_at"
    t.index ["merged_into_id"], name: "index_fictions_on_merged_into_id"
    t.index ["paused_at"], name: "index_fictions_on_paused_at"
    t.index ["slug"], name: "index_fictions_on_slug", unique: true
    t.index ["views"], name: "index_fictions_on_views"
  end

  create_table "genres", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "slug"
    t.string "name"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_genres_on_name", unique: true
    t.index ["slug"], name: "index_genres_on_slug", unique: true
  end

  create_table "job_stats", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.datetime "period_start", null: false
    t.string "job_class", null: false
    t.integer "jobs", null: false
    t.integer "failures", null: false
    t.float "duration_ms_sum", null: false
    t.float "duration_ms_max", null: false
    t.float "wait_ms_sum", null: false
    t.float "wait_ms_max", null: false
    t.string "error_sample", limit: 500
    t.datetime "created_at", null: false
    t.index ["period_start", "job_class"], name: "index_job_stats_on_period_start_and_job_class"
  end

  create_table "notification_mutes", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "fiction_id", null: false
    t.datetime "created_at", null: false
    t.index ["fiction_id"], name: "index_notification_mutes_on_fiction_id"
    t.index ["user_id", "fiction_id"], name: "index_notification_mutes_on_user_id_and_fiction_id", unique: true
  end

  create_table "notifications", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "fiction_id", null: false
    t.bigint "chapter_id", null: false
    t.integer "kind", default: 0, null: false
    t.integer "source", default: 0, null: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.index ["chapter_id"], name: "index_notifications_on_chapter_id"
    t.index ["fiction_id"], name: "index_notifications_on_fiction_id"
    t.index ["user_id", "chapter_id", "kind"], name: "index_notifications_on_user_id_and_chapter_id_and_kind", unique: true
    t.index ["user_id", "fiction_id"], name: "index_notifications_on_user_id_and_fiction_id"
    t.index ["user_id", "read_at", "created_at"], name: "index_notifications_on_user_id_and_read_at_and_created_at"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "oauth_access_grants", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "resource_owner_id", null: false
    t.bigint "application_id", null: false
    t.string "token", null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.string "scopes", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "revoked_at"
    t.string "code_challenge"
    t.string "code_challenge_method"
    t.index ["application_id"], name: "index_oauth_access_grants_on_application_id"
    t.index ["resource_owner_id"], name: "index_oauth_access_grants_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "resource_owner_id"
    t.bigint "application_id", null: false
    t.string "token", null: false
    t.string "refresh_token"
    t.integer "expires_in"
    t.string "scopes"
    t.datetime "created_at", null: false
    t.datetime "revoked_at"
    t.string "previous_refresh_token", default: "", null: false
    t.index ["application_id"], name: "index_oauth_access_tokens_on_application_id"
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true
    t.index ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "uid", null: false
    t.string "secret"
    t.text "redirect_uri", null: false
    t.string "scopes", default: "", null: false
    t.boolean "confidential", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "paragraph_reports", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "chapter_id", null: false
    t.integer "block_index", null: false
    t.string "quote", limit: 120, null: false
    t.string "digest", limit: 16, null: false
    t.string "message", limit: 500
    t.string "status", limit: 16, default: "open", null: false
    t.bigint "resolved_by_id"
    t.datetime "resolved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_id", "status"], name: "index_paragraph_reports_on_chapter_and_status"
    t.index ["resolved_by_id"], name: "index_paragraph_reports_on_resolved_by_id"
    t.index ["user_id", "chapter_id", "block_index", "digest", "status"], name: "index_paragraph_reports_on_open_lookup"
    t.index ["user_id", "chapter_id"], name: "index_paragraph_reports_on_user_and_chapter"
    t.index ["user_id"], name: "index_paragraph_reports_on_user_id"
  end

  create_table "pokemon_battles", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "attacker_id", null: false
    t.bigint "defender_id", null: false
    t.bigint "winner_id", null: false
    t.bigint "seed", null: false
    t.integer "engine_version", limit: 2, null: false
    t.json "attacker_team", null: false
    t.json "defender_team", null: false
    t.json "events", null: false
    t.integer "rating_delta_attacker", limit: 2, null: false
    t.integer "rating_delta_defender", limit: 2, null: false
    t.boolean "ranked", default: true, null: false
    t.boolean "friendly", default: false, null: false
    t.bigint "pokemon_season_id"
    t.datetime "created_at", null: false
    t.index ["attacker_id", "created_at"], name: "index_pokemon_battles_on_attacker_id_and_created_at"
    t.index ["defender_id", "created_at"], name: "index_pokemon_battles_on_defender_id_and_created_at"
    t.index ["pokemon_season_id", "attacker_id"], name: "index_pokemon_battles_on_season_and_attacker"
    t.index ["pokemon_season_id", "defender_id"], name: "index_pokemon_battles_on_season_and_defender"
    t.index ["pokemon_season_id"], name: "index_pokemon_battles_on_pokemon_season_id"
    t.index ["winner_id"], name: "index_pokemon_battles_on_winner_id"
  end

  create_table "pokemon_encounters", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id"
    t.string "guest_token", limit: 32
    t.bigint "pokemon_id", null: false
    t.string "source", limit: 16, default: "browse", null: false
    t.boolean "shiny", default: false, null: false
    t.string "status", limit: 16, default: "open", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guest_token"], name: "index_pokemon_encounters_on_guest_token"
    t.index ["pokemon_id"], name: "index_pokemon_encounters_on_pokemon_id"
    t.index ["user_id", "pokemon_id"], name: "index_pokemon_encounters_on_user_id_and_pokemon_id"
    t.index ["user_id", "status"], name: "index_pokemon_encounters_on_user_id_and_status"
  end

  create_table "pokemon_evolutions", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "from_id", null: false
    t.bigint "to_id", null: false
    t.integer "min_level", null: false
    t.json "characters"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["from_id", "to_id"], name: "index_pokemon_evolutions_on_from_id_and_to_id", unique: true
    t.index ["to_id"], name: "index_pokemon_evolutions_on_to_id"
  end

  create_table "pokemon_line_releases", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "line_root_id", null: false
    t.bigint "pokemon_season_id", null: false
    t.integer "candies", default: 0, null: false
    t.datetime "created_at", null: false
    t.index ["line_root_id"], name: "fk_rails_8b405cb2c5"
    t.index ["pokemon_season_id"], name: "index_pokemon_line_releases_on_pokemon_season_id"
    t.index ["user_id", "line_root_id", "pokemon_season_id"], name: "index_pokemon_line_releases_on_user_line_season", unique: true
    t.index ["user_id"], name: "index_pokemon_line_releases_on_user_id"
  end

  create_table "pokemon_raid_badges", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "pokemon_id", null: false
    t.bigint "pokemon_raid_id", null: false
    t.datetime "created_at", null: false
    t.string "tier", default: "join", null: false
    t.index ["pokemon_id"], name: "index_pokemon_raid_badges_on_pokemon_id"
    t.index ["pokemon_raid_id"], name: "index_pokemon_raid_badges_on_pokemon_raid_id"
    t.index ["user_id", "pokemon_id"], name: "index_pokemon_raid_badges_on_user_and_pokemon", unique: true
    t.index ["user_id"], name: "index_pokemon_raid_badges_on_user_id"
  end

  create_table "pokemon_raids", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "pokemon_id", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.integer "hp_total", null: false
    t.integer "damage_dealt", default: 0, null: false
    t.datetime "settled_at"
    t.boolean "won", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pokemon_id"], name: "index_pokemon_raids_on_pokemon_id"
    t.index ["starts_at"], name: "index_pokemon_raids_on_starts_at", unique: true
  end

  create_table "pokemon_seasons", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "number", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.datetime "closed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["number"], name: "index_pokemon_seasons_on_number", unique: true
    t.index ["starts_on"], name: "index_pokemon_seasons_on_starts_on"
  end

  create_table "pokemon_type_relations", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "pokemon_id", null: false
    t.bigint "pokemon_type_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pokemon_id", "pokemon_type_id"], name: "index_pokemon_type_relations_on_pokemon_id_and_pokemon_type_id", unique: true
    t.index ["pokemon_id"], name: "index_pokemon_type_relations_on_pokemon_id"
    t.index ["pokemon_type_id"], name: "index_pokemon_type_relations_on_pokemon_type_id"
  end

  create_table "pokemon_types", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "key", limit: 16, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_pokemon_types_on_key", unique: true
  end

  create_table "pokemons", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "line_root_id", null: false
    t.integer "dex_id"
    t.string "slug", null: false
    t.string "name", null: false
    t.integer "base_hp", limit: 2, null: false
    t.integer "base_attack", limit: 2, null: false
    t.integer "rarity", null: false
    t.boolean "wild", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "raid_only", default: false, null: false
    t.index ["line_root_id"], name: "index_pokemons_on_line_root_id"
    t.index ["name"], name: "index_pokemons_on_name", unique: true
    t.index ["raid_only"], name: "index_pokemons_on_raid_only"
  end

  create_table "publication_tags", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "publication_id"
    t.bigint "tag_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["publication_id"], name: "index_publication_tags_on_publication_id"
    t.index ["tag_id"], name: "index_publication_tags_on_tag_id"
  end

  create_table "publications", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "slug", null: false
    t.string "type", null: false
    t.string "title", null: false
    t.string "excerpt", limit: 300
    t.boolean "highlight", default: false
    t.bigint "user_id", null: false
    t.integer "comments_count", default: 0
    t.integer "views", default: 0
    t.string "status", limit: 16, default: "published", null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["created_at"], name: "index_publications_on_created_at"
    t.index ["deleted_at", "status"], name: "index_publications_on_deleted_status"
    t.index ["slug"], name: "index_publications_on_slug", unique: true
    t.index ["user_id"], name: "index_publications_on_user_id"
    t.index ["views"], name: "index_publications_on_views"
  end

  create_table "raid_attacks", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "pokemon_raid_id", null: false
    t.bigint "user_id", null: false
    t.integer "damage", null: false
    t.bigint "seed", null: false
    t.json "attacker_team", null: false
    t.json "defender_team", null: false
    t.json "events", null: false
    t.datetime "created_at", null: false
    t.index ["pokemon_raid_id", "user_id", "created_at"], name: "index_raid_attacks_on_raid_user_created"
    t.index ["pokemon_raid_id"], name: "index_raid_attacks_on_pokemon_raid_id"
    t.index ["user_id", "created_at"], name: "index_raid_attacks_on_user_and_created"
    t.index ["user_id"], name: "index_raid_attacks_on_user_id"
  end

  create_table "reading_chapter_reads", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "fiction_id", null: false
    t.bigint "chapter_id", null: false
    t.datetime "completed_at", null: false
    t.string "source", limit: 16, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_id"], name: "index_reading_chapter_reads_on_chapter_id"
    t.index ["fiction_id"], name: "index_reading_chapter_reads_on_fiction_id"
    t.index ["user_id", "chapter_id"], name: "index_reading_chapter_reads_on_user_id_and_chapter_id", unique: true
    t.index ["user_id", "fiction_id"], name: "index_reading_chapter_reads_on_user_id_and_fiction_id"
  end

  create_table "reading_progresses", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "fiction_id", null: false
    t.bigint "user_id", null: false
    t.bigint "chapter_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "resume_at"
    t.string "resume_quote", limit: 120
    t.integer "resume_block_index"
    t.decimal "resume_percent", precision: 5, scale: 2
    t.string "resume_digest", limit: 64
    t.integer "completed_count", default: 0, null: false
    t.bigint "legacy_read_through_chapter_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_id"], name: "index_reading_progresses_on_chapter_id"
    t.index ["created_at", "fiction_id"], name: "index_reading_progresses_on_created_at_and_fiction_id"
    t.index ["fiction_id"], name: "index_reading_progresses_on_fiction_id"
    t.index ["legacy_read_through_chapter_id"], name: "index_reading_progresses_on_legacy_read_through_chapter_id"
    t.index ["status"], name: "index_reading_progresses_on_status"
    t.index ["user_id", "fiction_id"], name: "index_reading_progresses_on_user_id_and_fiction_id", unique: true
    t.index ["user_id", "updated_at"], name: "index_reading_progresses_on_user_id_and_updated_at"
    t.index ["user_id"], name: "index_reading_progresses_on_user_id"
  end

  create_table "request_stats", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.datetime "period_start", null: false
    t.string "endpoint", null: false
    t.integer "requests", null: false
    t.integer "server_errors", null: false
    t.string "error_sample", limit: 500
    t.float "duration_ms_sum", null: false
    t.float "duration_ms_p50", null: false
    t.float "duration_ms_p95", null: false
    t.float "duration_ms_max", null: false
    t.float "db_ms_sum", null: false
    t.float "db_ms_p95", null: false
    t.float "view_ms_sum", null: false
    t.float "view_ms_p95", null: false
    t.integer "queries_sum", null: false
    t.integer "queries_p95", null: false
    t.bigint "bytes_sum", null: false
    t.integer "bytes_p95", null: false
    t.datetime "created_at", null: false
    t.index ["period_start", "endpoint"], name: "index_request_stats_on_period_start_and_endpoint"
  end

  create_table "scanlator_chapter_posts", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "scanlator_id", null: false
    t.bigint "chapter_id", null: false
    t.datetime "posted_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_id"], name: "index_scanlator_chapter_posts_on_chapter_id"
    t.index ["scanlator_id", "chapter_id"], name: "index_scanlator_chapter_posts_on_scanlator_and_chapter", unique: true
    t.index ["scanlator_id"], name: "index_scanlator_chapter_posts_on_scanlator_id"
  end

  create_table "scanlator_duplicate_dismissals", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "scanlator_id", null: false
    t.bigint "other_scanlator_id", null: false
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["other_scanlator_id"], name: "index_scanlator_duplicate_dismissals_on_other_scanlator_id"
    t.index ["scanlator_id", "other_scanlator_id"], name: "index_scanlator_duplicate_dismissals_on_pair", unique: true
    t.index ["scanlator_id"], name: "index_scanlator_duplicate_dismissals_on_scanlator_id"
    t.index ["user_id"], name: "index_scanlator_duplicate_dismissals_on_user_id"
    t.check_constraint "`scanlator_id` < `other_scanlator_id`", name: "scanlator_duplicate_dismissals_ordered_pair"
  end

  create_table "scanlator_users", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "scanlator_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["scanlator_id"], name: "index_scanlator_users_on_scanlator_id"
    t.index ["user_id"], name: "index_scanlator_users_on_user_id"
  end

  create_table "scanlators", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "slug", null: false
    t.string "telegram_id"
    t.string "bank_url"
    t.string "extra_url"
    t.string "title", null: false
    t.string "description"
    t.string "notice"
    t.boolean "convertable", default: true
    t.integer "fictions_count", default: 0, null: false
    t.integer "members_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "telegram_ready_at"
    t.datetime "deleted_at"
    t.bigint "merged_into_id"
    t.index ["deleted_at"], name: "index_scanlators_on_deleted_at"
    t.index ["merged_into_id"], name: "index_scanlators_on_merged_into_id"
    t.index ["slug"], name: "index_scanlators_on_slug", unique: true
  end

  create_table "search_empty_queries", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.date "day", null: false
    t.string "query", limit: 120, null: false
    t.integer "count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["day", "query"], name: "index_search_empty_queries_on_day_and_query", unique: true
  end

  create_table "season_results", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "pokemon_season_id", null: false
    t.bigint "user_id", null: false
    t.integer "place", null: false
    t.float "percentile", limit: 53, null: false
    t.float "glicko_rating", limit: 53, null: false
    t.float "glicko_deviation", limit: 53, null: false
    t.float "glicko_floor", limit: 53, null: false
    t.integer "battles", default: 0, null: false
    t.integer "wins", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pokemon_season_id", "place"], name: "index_season_results_on_pokemon_season_id_and_place"
    t.index ["pokemon_season_id", "user_id"], name: "index_season_results_on_pokemon_season_id_and_user_id", unique: true
    t.index ["pokemon_season_id"], name: "index_season_results_on_pokemon_season_id"
    t.index ["user_id"], name: "index_season_results_on_user_id"
  end

  create_table "showcase_season_entries", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "showcase_season_id", null: false
    t.bigint "fiction_id", null: false
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fiction_id"], name: "index_showcase_season_entries_on_fiction_id"
    t.index ["showcase_season_id", "fiction_id"], name: "index_showcase_season_entries_on_season_and_fiction", unique: true
    t.index ["showcase_season_id", "position"], name: "index_showcase_season_entries_on_season_and_position", unique: true
    t.index ["showcase_season_id"], name: "index_showcase_season_entries_on_showcase_season_id"
  end

  create_table "showcase_seasons", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "name", null: false
    t.boolean "current", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["current"], name: "index_showcase_seasons_on_current"
  end

  create_table "site_announcements", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "slug", null: false
    t.string "kind", default: "news", null: false
    t.string "title", null: false
    t.string "body"
    t.string "cta_label", null: false
    t.string "cta_path", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.integer "priority", default: 0, null: false
    t.string "audience", default: "everyone", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_site_announcements_on_slug", unique: true
    t.index ["starts_at", "ends_at", "priority"], name: "index_site_announcements_on_starts_at_and_ends_at_and_priority"
  end

  create_table "site_credit_ledger_entries", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "delta", null: false
    t.string "reason", null: false
    t.string "reference_type"
    t.bigint "reference_id"
    t.bigint "buymeacoffee_event_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["buymeacoffee_event_id"], name: "index_site_credit_ledger_entries_on_buymeacoffee_event_id"
    t.index ["reference_type", "reference_id"], name: "index_site_credit_ledger_on_reference"
    t.index ["user_id", "created_at"], name: "index_site_credit_ledger_on_user_and_created"
    t.index ["user_id"], name: "index_site_credit_ledger_entries_on_user_id"
  end

  create_table "solid_cache_entries", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.binary "key", limit: 1024, null: false
    t.binary "value", size: :long, null: false
    t.datetime "created_at", null: false
    t.bigint "key_hash", null: false
    t.integer "byte_size", null: false
    t.index ["byte_size"], name: "index_solid_cache_entries_on_byte_size"
    t.index ["key_hash", "byte_size"], name: "index_solid_cache_entries_on_key_hash_and_byte_size"
    t.index ["key_hash"], name: "index_solid_cache_entries_on_key_hash", unique: true
  end

  create_table "solid_queue_blocked_executions", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.string "concurrency_key", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.index ["concurrency_key", "priority", "job_id"], name: "index_solid_queue_blocked_executions_for_release"
    t.index ["expires_at", "concurrency_key"], name: "index_solid_queue_blocked_executions_for_maintenance"
    t.index ["job_id"], name: "index_solid_queue_blocked_executions_on_job_id", unique: true
  end

  create_table "solid_queue_claimed_executions", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "process_id"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_claimed_executions_on_job_id", unique: true
    t.index ["process_id", "job_id"], name: "index_solid_queue_claimed_executions_on_process_id_and_job_id"
  end

  create_table "solid_queue_failed_executions", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.text "error"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_failed_executions_on_job_id", unique: true
  end

  create_table "solid_queue_jobs", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "queue_name", null: false
    t.string "class_name", null: false
    t.text "arguments"
    t.integer "priority", default: 0, null: false
    t.string "active_job_id"
    t.datetime "scheduled_at"
    t.datetime "finished_at"
    t.string "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active_job_id"], name: "index_solid_queue_jobs_on_active_job_id"
    t.index ["class_name"], name: "index_solid_queue_jobs_on_class_name"
    t.index ["finished_at"], name: "index_solid_queue_jobs_on_finished_at"
    t.index ["queue_name", "finished_at"], name: "index_solid_queue_jobs_for_filtering"
    t.index ["scheduled_at", "finished_at"], name: "index_solid_queue_jobs_for_alerting"
  end

  create_table "solid_queue_pauses", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "queue_name", null: false
    t.datetime "created_at", null: false
    t.index ["queue_name"], name: "index_solid_queue_pauses_on_queue_name", unique: true
  end

  create_table "solid_queue_processes", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "kind", null: false
    t.datetime "last_heartbeat_at", null: false
    t.bigint "supervisor_id"
    t.integer "pid", null: false
    t.string "hostname"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.index ["last_heartbeat_at"], name: "index_solid_queue_processes_on_last_heartbeat_at"
    t.index ["name", "supervisor_id"], name: "index_solid_queue_processes_on_name_and_supervisor_id", unique: true
    t.index ["supervisor_id"], name: "index_solid_queue_processes_on_supervisor_id"
  end

  create_table "solid_queue_ready_executions", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_ready_executions_on_job_id", unique: true
    t.index ["priority", "job_id"], name: "index_solid_queue_poll_all"
    t.index ["queue_name", "priority", "job_id"], name: "index_solid_queue_poll_by_queue"
  end

  create_table "solid_queue_recurring_executions", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "task_key", null: false
    t.datetime "run_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_recurring_executions_on_job_id", unique: true
    t.index ["task_key", "run_at"], name: "index_solid_queue_recurring_executions_on_task_key_and_run_at", unique: true
  end

  create_table "solid_queue_recurring_tasks", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "key", null: false
    t.string "schedule", null: false
    t.string "command", limit: 2048
    t.string "class_name"
    t.text "arguments"
    t.string "queue_name"
    t.integer "priority", default: 0
    t.boolean "static", default: true, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_solid_queue_recurring_tasks_on_key", unique: true
    t.index ["static"], name: "index_solid_queue_recurring_tasks_on_static"
  end

  create_table "solid_queue_scheduled_executions", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "scheduled_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_scheduled_executions_on_job_id", unique: true
    t.index ["scheduled_at", "priority", "job_id"], name: "index_solid_queue_dispatch_all"
  end

  create_table "solid_queue_semaphores", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.string "key", null: false
    t.integer "value", default: 1, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_solid_queue_semaphores_on_expires_at"
    t.index ["key", "value"], name: "index_solid_queue_semaphores_on_key_and_value"
    t.index ["key"], name: "index_solid_queue_semaphores_on_key", unique: true
  end

  create_table "tags", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "telegram_links", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "chat_id"
    t.string "token_digest"
    t.datetime "token_expires_at"
    t.datetime "linked_at"
    t.datetime "revoked_at"
    t.bigint "last_notification_id", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_id"], name: "index_telegram_links_on_chat_id", unique: true
    t.index ["token_digest"], name: "index_telegram_links_on_token_digest", unique: true
    t.index ["user_id"], name: "index_telegram_links_on_user_id", unique: true
  end

  create_table "trainer_daily_quests", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.date "quest_on", null: false
    t.string "quest_key", limit: 64, null: false
    t.integer "progress", default: 0, null: false
    t.integer "target", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "quest_on", "quest_key"], name: "index_trainer_daily_quests_on_user_day_key", unique: true
    t.index ["user_id"], name: "index_trainer_daily_quests_on_user_id"
  end

  create_table "trainer_items", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "item_key", limit: 64, null: false
    t.integer "quantity", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "item_key"], name: "index_trainer_items_on_user_and_key", unique: true
    t.index ["user_id"], name: "index_trainer_items_on_user_id"
  end

  create_table "trainer_profiles", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.float "glicko_rating", limit: 53, default: 1500.0, null: false
    t.float "glicko_deviation", limit: 53, default: 350.0, null: false
    t.float "glicko_volatility", limit: 53, default: 0.06, null: false
    t.virtual "glicko_floor", type: :float, limit: 53, as: "(`glicko_rating` - (2 * `glicko_deviation`))", stored: true
    t.datetime "last_catch_at"
    t.datetime "last_training_at"
    t.datetime "last_studio_visit_at"
    t.integer "candies", default: 0, null: false
    t.date "weekly_streak_claimed_on"
    t.json "item_effects", null: false
    t.datetime "last_battle_at"
    t.bigint "pinned_opponent_id"
    t.datetime "pinned_until"
    t.json "attack_team_ids"
    t.json "defense_team_ids"
    t.datetime "opponent_rerolled_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["glicko_floor", "user_id"], name: "index_trainer_profiles_on_glicko_rank", order: { glicko_floor: :desc }
    t.index ["user_id"], name: "index_trainer_profiles_on_user_id", unique: true
  end

  create_table "user_content_filters", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "max_content_rating"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_user_content_filters_on_user_id", unique: true
  end

  create_table "user_hidden_packages", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "package_key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "package_key"], name: "index_user_hidden_packages_on_user_id_and_package_key", unique: true
    t.index ["user_id"], name: "index_user_hidden_packages_on_user_id"
  end

  create_table "user_pokemons", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "pokemon_id"
    t.boolean "shiny", default: false, null: false
    t.bigint "line_root_id", null: false
    t.bigint "user_id"
    t.integer "current_level", default: 0
    t.integer "battle_experience", default: 0
    t.string "character"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["line_root_id"], name: "index_user_pokemons_on_line_root_id"
    t.index ["pokemon_id"], name: "index_user_pokemons_on_pokemon_id"
    t.index ["user_id", "line_root_id"], name: "index_user_pokemons_on_user_id_and_line_root_id", unique: true
    t.index ["user_id"], name: "index_user_pokemons_on_user_id"
  end

  create_table "users", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name", null: false
    t.boolean "admin", default: false
    t.bigint "avatar_id"
    t.bigint "latest_read_comment_id"
    t.bigint "latest_read_paragraph_report_id"
    t.date "adult_content_acknowledged_at"
    t.boolean "notifications_enabled", default: true, null: false
    t.boolean "hide_ai_translations", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.integer "site_credits", default: 0, null: false
    t.string "buymeacoffee_tier"
    t.datetime "ads_free_until"
    t.index ["avatar_id"], name: "index_users_on_avatar_id"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["latest_read_comment_id"], name: "index_users_on_latest_read_comment_id"
    t.index ["latest_read_paragraph_report_id"], name: "index_users_on_latest_read_paragraph_report_id"
    t.index ["name"], name: "index_users_on_name", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "youtube_channels", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "channel_id", null: false
    t.string "title", null: false
    t.string "thumbnail", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "youtube_videos", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "slug", null: false
    t.bigint "youtube_channel_id", null: false
    t.string "video_id", null: false
    t.string "title", null: false
    t.string "thumbnail", null: false
    t.string "tags"
    t.integer "comments_count", default: 0
    t.integer "views", default: 0
    t.datetime "published_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deleted_at"
    t.index ["published_at"], name: "index_youtube_videos_on_published_at"
    t.index ["views"], name: "index_youtube_videos_on_views"
    t.index ["youtube_channel_id", "published_at"], name: "index_youtube_videos_on_channel_id_and_published_at"
    t.index ["youtube_channel_id"], name: "index_youtube_videos_on_youtube_channel_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "api_tokens", "users"
  add_foreign_key "audiobook_entitlements", "chapters", on_delete: :cascade
  add_foreign_key "audiobook_entitlements", "users"
  add_foreign_key "audiobook_requests", "fictions", on_delete: :cascade
  add_foreign_key "audiobook_requests", "users"
  add_foreign_key "avatars", "contests", on_delete: :nullify
  add_foreign_key "bookshelf_fictions", "bookshelves"
  add_foreign_key "bookshelf_fictions", "fictions"
  add_foreign_key "bookshelves", "users"
  add_foreign_key "buymeacoffee_events", "users"
  add_foreign_key "candy_transactions", "users", on_delete: :cascade
  add_foreign_key "chapter_audios", "chapters", on_delete: :cascade
  add_foreign_key "chapter_revisions", "api_tokens", on_delete: :nullify
  add_foreign_key "chapter_revisions", "chapters"
  add_foreign_key "chapter_revisions", "oauth_applications", on_delete: :nullify
  add_foreign_key "chapter_revisions", "users"
  add_foreign_key "chapter_scanlators", "chapters"
  add_foreign_key "chapter_scanlators", "scanlators"
  add_foreign_key "chapter_thanks", "chapters", on_delete: :cascade
  add_foreign_key "chapter_thanks", "users", on_delete: :cascade
  add_foreign_key "chapters", "api_tokens", on_delete: :nullify
  add_foreign_key "chapters", "fictions", on_delete: :cascade
  add_foreign_key "chapters", "users", on_delete: :cascade
  add_foreign_key "chat_messages", "users"
  add_foreign_key "comments", "comments", column: "parent_id", on_delete: :cascade
  add_foreign_key "comments", "users", on_delete: :cascade
  add_foreign_key "contest_awards", "contest_entries", on_delete: :cascade
  add_foreign_key "contest_awards", "contest_prizes", on_delete: :cascade
  add_foreign_key "contest_awards", "contests", on_delete: :cascade
  add_foreign_key "contest_entries", "contests", on_delete: :cascade
  add_foreign_key "contest_entries", "fictions", on_delete: :cascade
  add_foreign_key "contest_entries", "scanlators", on_delete: :nullify
  add_foreign_key "contest_entries", "users", column: "reviewed_by_id", on_delete: :nullify
  add_foreign_key "contest_entries", "users", column: "submitter_id", on_delete: :nullify
  add_foreign_key "contest_entry_authors", "contest_entries", on_delete: :cascade
  add_foreign_key "contest_entry_authors", "users", on_delete: :cascade
  add_foreign_key "contest_jurors", "contests", on_delete: :cascade
  add_foreign_key "contest_jurors", "users", on_delete: :cascade
  add_foreign_key "contest_prizes", "avatars", on_delete: :nullify
  add_foreign_key "contest_prizes", "contests", on_delete: :cascade
  add_foreign_key "contests", "contests", column: "source_contest_id", on_delete: :nullify
  add_foreign_key "contests", "genres", column: "required_genre_id", on_delete: :nullify
  add_foreign_key "epub_export_requests", "users"
  add_foreign_key "feature_requests", "buymeacoffee_events"
  add_foreign_key "feature_requests", "users"
  add_foreign_key "fiction_covers", "fictions", on_delete: :cascade
  add_foreign_key "fiction_duplicate_dismissals", "fictions", column: "other_fiction_id", on_delete: :cascade
  add_foreign_key "fiction_duplicate_dismissals", "fictions", on_delete: :cascade
  add_foreign_key "fiction_duplicate_dismissals", "users", on_delete: :nullify
  add_foreign_key "fiction_genres", "fictions"
  add_foreign_key "fiction_genres", "genres"
  add_foreign_key "fiction_glossary_entries", "fictions", on_delete: :cascade
  add_foreign_key "fiction_ratings", "fictions"
  add_foreign_key "fiction_ratings", "users"
  add_foreign_key "fiction_reviews", "comments", on_delete: :cascade
  add_foreign_key "fiction_reviews", "fictions", on_delete: :cascade
  add_foreign_key "fiction_reviews", "users", on_delete: :cascade
  add_foreign_key "fiction_scanlators", "fictions"
  add_foreign_key "fiction_scanlators", "scanlators"
  add_foreign_key "fiction_tag_links", "fiction_tags", on_delete: :cascade
  add_foreign_key "fiction_tag_links", "fictions", on_delete: :cascade
  add_foreign_key "fictions", "fictions", column: "merged_into_id", on_delete: :nullify
  add_foreign_key "notification_mutes", "fictions"
  add_foreign_key "notification_mutes", "users"
  add_foreign_key "notifications", "chapters"
  add_foreign_key "notifications", "fictions"
  add_foreign_key "notifications", "users"
  add_foreign_key "oauth_access_grants", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_grants", "users", column: "resource_owner_id"
  add_foreign_key "oauth_access_tokens", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_tokens", "users", column: "resource_owner_id"
  add_foreign_key "paragraph_reports", "chapters", on_delete: :cascade
  add_foreign_key "paragraph_reports", "users", column: "resolved_by_id", on_delete: :nullify
  add_foreign_key "paragraph_reports", "users", on_delete: :cascade
  add_foreign_key "pokemon_battles", "pokemon_seasons"
  add_foreign_key "pokemon_battles", "users", column: "attacker_id", on_delete: :cascade
  add_foreign_key "pokemon_battles", "users", column: "defender_id", on_delete: :cascade
  add_foreign_key "pokemon_battles", "users", column: "winner_id", on_delete: :cascade
  add_foreign_key "pokemon_encounters", "pokemons", on_delete: :cascade
  add_foreign_key "pokemon_encounters", "users", on_delete: :cascade
  add_foreign_key "pokemon_evolutions", "pokemons", column: "from_id"
  add_foreign_key "pokemon_evolutions", "pokemons", column: "to_id"
  add_foreign_key "pokemon_line_releases", "pokemon_seasons", on_delete: :cascade
  add_foreign_key "pokemon_line_releases", "pokemons", column: "line_root_id", on_delete: :cascade
  add_foreign_key "pokemon_line_releases", "users", on_delete: :cascade
  add_foreign_key "pokemon_raid_badges", "pokemon_raids"
  add_foreign_key "pokemon_raid_badges", "pokemons"
  add_foreign_key "pokemon_raid_badges", "users"
  add_foreign_key "pokemon_raids", "pokemons"
  add_foreign_key "pokemon_type_relations", "pokemon_types"
  add_foreign_key "pokemon_type_relations", "pokemons"
  add_foreign_key "pokemons", "pokemons", column: "line_root_id"
  add_foreign_key "publication_tags", "publications"
  add_foreign_key "publication_tags", "tags"
  add_foreign_key "publications", "users", on_delete: :cascade
  add_foreign_key "raid_attacks", "pokemon_raids"
  add_foreign_key "raid_attacks", "users"
  add_foreign_key "reading_chapter_reads", "chapters", on_delete: :cascade
  add_foreign_key "reading_chapter_reads", "fictions", on_delete: :cascade
  add_foreign_key "reading_chapter_reads", "users", on_delete: :cascade
  add_foreign_key "reading_progresses", "chapters", column: "legacy_read_through_chapter_id", on_delete: :nullify
  add_foreign_key "reading_progresses", "chapters", on_delete: :cascade
  add_foreign_key "reading_progresses", "fictions", on_delete: :cascade
  add_foreign_key "reading_progresses", "users", on_delete: :cascade
  add_foreign_key "scanlator_chapter_posts", "chapters", on_delete: :cascade
  add_foreign_key "scanlator_chapter_posts", "scanlators", on_delete: :cascade
  add_foreign_key "scanlator_duplicate_dismissals", "scanlators", column: "other_scanlator_id", on_delete: :cascade
  add_foreign_key "scanlator_duplicate_dismissals", "scanlators", on_delete: :cascade
  add_foreign_key "scanlator_duplicate_dismissals", "users", on_delete: :nullify
  add_foreign_key "scanlator_users", "scanlators"
  add_foreign_key "scanlator_users", "users"
  add_foreign_key "scanlators", "scanlators", column: "merged_into_id", on_delete: :nullify
  add_foreign_key "season_results", "pokemon_seasons"
  add_foreign_key "season_results", "users", on_delete: :cascade
  add_foreign_key "showcase_season_entries", "fictions"
  add_foreign_key "showcase_season_entries", "showcase_seasons"
  add_foreign_key "site_credit_ledger_entries", "buymeacoffee_events"
  add_foreign_key "site_credit_ledger_entries", "users"
  add_foreign_key "solid_queue_blocked_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_claimed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_failed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_ready_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_recurring_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_scheduled_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "telegram_links", "users"
  add_foreign_key "trainer_daily_quests", "users", on_delete: :cascade
  add_foreign_key "trainer_items", "users", on_delete: :cascade
  add_foreign_key "trainer_profiles", "users", on_delete: :cascade
  add_foreign_key "user_content_filters", "users", on_delete: :cascade
  add_foreign_key "user_hidden_packages", "users", on_delete: :cascade
  add_foreign_key "user_pokemons", "pokemons"
  add_foreign_key "user_pokemons", "pokemons", column: "line_root_id"
  add_foreign_key "user_pokemons", "users"
  add_foreign_key "users", "avatars"
  add_foreign_key "users", "comments", column: "latest_read_comment_id"
  add_foreign_key "users", "paragraph_reports", column: "latest_read_paragraph_report_id"
  add_foreign_key "youtube_videos", "youtube_channels"
end
