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

ActiveRecord::Schema[8.1].define(version: 2026_12_01_180000) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "activities", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "trackable_type", null: false
    t.integer "trackable_id", null: false
    t.string "activity_type", null: false
    t.text "details"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_activities_on_created_at"
    t.index ["trackable_type", "trackable_id"], name: "index_activities_on_trackable"
    t.index ["user_id"], name: "index_activities_on_user_id"
  end

  create_table "album_tracks", force: :cascade do |t|
    t.integer "album_id", null: false
    t.string "provider_id", null: false
    t.string "title", null: false
    t.integer "disc_number"
    t.integer "track_number"
    t.integer "duration_ms"
    t.string "isrc"
    t.string "content_rating"
    t.string "release_date"
    t.json "credits", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["album_id", "disc_number", "track_number"], name: "idx_on_album_id_disc_number_track_number_43074271be"
    t.index ["album_id", "provider_id"], name: "index_album_tracks_on_album_id_and_provider_id", unique: true
    t.index ["album_id"], name: "index_album_tracks_on_album_id"
  end

  create_table "albums", force: :cascade do |t|
    t.string "title"
    t.string "artist"
    t.integer "release_year"
    t.string "genre"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "thumbnail_url"
    t.string "api_id"
    t.string "external_url"
    t.json "metadata_credits_data", default: [], null: false
    t.json "metadata_details", default: {}, null: false
    t.index ["api_id"], name: "index_albums_on_api_id"
    t.index ["created_at"], name: "index_albums_on_created_at"
  end

  create_table "api_configurations", force: :cascade do |t|
    t.string "source_name"
    t.string "media_type"
    t.boolean "is_active"
    t.string "access_token"
    t.string "base_url"
    t.text "options"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "bluesky_oauth_entries", id: :string, force: :cascade do |t|
    t.text "value", null: false
    t.datetime "expires_at", null: false
    t.index ["expires_at"], name: "index_bluesky_oauth_entries_on_expires_at"
  end

  create_table "book_chapter_completions", force: :cascade do |t|
    t.integer "book_reading_pass_id", null: false
    t.integer "book_chapter_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["book_chapter_id"], name: "index_book_chapter_completions_on_book_chapter_id"
    t.index ["book_reading_pass_id", "book_chapter_id"], name: "book_pass_chapter", unique: true
    t.index ["book_reading_pass_id"], name: "index_book_chapter_completions_on_book_reading_pass_id"
  end

  create_table "book_chapters", force: :cascade do |t|
    t.integer "book_edition_id", null: false
    t.string "identity_key", null: false
    t.integer "position", null: false
    t.string "label"
    t.string "title"
    t.string "part"
    t.string "provenance", default: "manual", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["book_edition_id", "identity_key"], name: "index_book_chapters_on_book_edition_id_and_identity_key", unique: true
    t.index ["book_edition_id", "position"], name: "index_book_chapters_on_book_edition_id_and_position", unique: true
    t.index ["book_edition_id"], name: "index_book_chapters_on_book_edition_id"
  end

  create_table "book_editions", force: :cascade do |t|
    t.integer "book_id", null: false
    t.string "identity_key", null: false
    t.string "label", null: false
    t.string "format", null: false
    t.string "structure_kind", default: "chapters", null: false
    t.string "source", default: "manual", null: false
    t.string "source_id"
    t.string "source_url"
    t.string "isbn"
    t.date "published_on"
    t.boolean "complete_chapter_list", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["book_id", "identity_key"], name: "index_book_editions_on_book_id_and_identity_key", unique: true
    t.index ["book_id"], name: "index_book_editions_on_book_id"
  end

  create_table "book_reading_passes", force: :cascade do |t|
    t.integer "library_item_id", null: false
    t.integer "book_edition_id", null: false
    t.integer "number", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["book_edition_id"], name: "index_book_reading_passes_on_book_edition_id"
    t.index ["library_item_id", "book_edition_id", "number"], name: "book_pass_number", unique: true
    t.index ["library_item_id"], name: "index_book_reading_passes_on_library_item_id"
  end

  create_table "books", force: :cascade do |t|
    t.string "title"
    t.string "author"
    t.string "publisher"
    t.integer "release_year"
    t.string "api_id"
    t.string "external_url"
    t.string "thumbnail_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "metadata_credits_data", default: [], null: false
    t.json "metadata_details", default: {}, null: false
    t.index ["api_id"], name: "index_books_on_api_id"
    t.index ["created_at"], name: "index_books_on_created_at"
  end

  create_table "borrow_requests", force: :cascade do |t|
    t.integer "borrower_id", null: false
    t.integer "lender_id", null: false
    t.integer "library_item_id", null: false
    t.integer "status", default: 0, null: false
    t.text "message"
    t.text "lender_notes"
    t.date "due_date"
    t.datetime "approved_at"
    t.datetime "picked_up_at"
    t.datetime "returned_at"
    t.datetime "last_reminder_sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["borrower_id", "status"], name: "index_borrow_requests_on_borrower_id_and_status"
    t.index ["borrower_id"], name: "index_borrow_requests_on_borrower_id"
    t.index ["lender_id", "status"], name: "index_borrow_requests_on_lender_id_and_status"
    t.index ["lender_id"], name: "index_borrow_requests_on_lender_id"
    t.index ["library_item_id", "status"], name: "index_borrow_requests_on_library_item_id_and_status"
    t.index ["library_item_id"], name: "index_borrow_requests_on_library_item_id"
  end

  create_table "comic_issues", force: :cascade do |t|
    t.integer "comic_id", null: false
    t.string "title"
    t.string "release_date"
    t.string "publisher"
    t.string "thumbnail_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "issue_number"
    t.text "summary"
    t.boolean "read", default: false, null: false
    t.date "read_at"
    t.string "rating"
    t.text "review"
    t.string "provider_id"
    t.json "credits", default: [], null: false
    t.json "metadata_details", default: {}, null: false
    t.index ["comic_id", "provider_id"], name: "index_comic_issues_on_comic_id_and_provider_id", unique: true
    t.index ["comic_id"], name: "index_comic_issues_on_comic_id"
    t.index ["created_at"], name: "index_comic_issues_on_created_at"
  end

  create_table "comics", force: :cascade do |t|
    t.string "title"
    t.integer "issue_number"
    t.string "publisher"
    t.string "writer"
    t.string "artist"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "thumbnail_url"
    t.string "api_id"
    t.string "external_url"
    t.json "metadata_credits_data", default: [], null: false
    t.json "metadata_details", default: {}, null: false
    t.index ["api_id"], name: "index_comics_on_api_id"
    t.index ["created_at"], name: "index_comics_on_created_at"
  end

  create_table "comments", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "commentable_type", null: false
    t.integer "commentable_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "parent_id"
    t.index ["commentable_type", "commentable_id"], name: "index_comments_on_commentable"
    t.index ["created_at"], name: "index_comments_on_created_at"
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "consumption_pass_entries", force: :cascade do |t|
    t.integer "consumption_pass_id", null: false
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.datetime "consumed_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["consumption_pass_id", "item_type", "item_id"], name: "index_pass_entries_on_pass_and_item", unique: true
    t.index ["consumption_pass_id"], name: "index_consumption_pass_entries_on_consumption_pass_id"
  end

  create_table "consumption_passes", force: :cascade do |t|
    t.integer "library_item_id", null: false
    t.integer "number", default: 1, null: false
    t.string "status", default: "active", null: false
    t.date "started_on"
    t.date "completed_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["library_item_id", "number"], name: "index_consumption_passes_on_library_item_id_and_number", unique: true
    t.index ["library_item_id"], name: "index_consumption_passes_on_library_item_id"
    t.index ["library_item_id"], name: "index_consumption_passes_one_active_per_item", unique: true, where: "status = 'active'"
  end

  create_table "cover_imports", force: :cascade do |t|
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.string "source_url", null: false
    t.string "state", default: "pending", null: false
    t.integer "attempts", default: 0, null: false
    t.string "failure_reason"
    t.datetime "attempted_at"
    t.datetime "ready_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_type", "item_id"], name: "index_cover_imports_on_item"
    t.index ["item_type", "item_id"], name: "unique_cover_import_item", unique: true
    t.index ["state", "attempted_at"], name: "index_cover_imports_on_state_and_attempted_at"
  end

  create_table "edit_suggestions", force: :cascade do |t|
    t.string "suggestable_type", null: false
    t.integer "suggestable_id", null: false
    t.integer "user_id", null: false
    t.string "status"
    t.json "proposed_changes"
    t.text "admin_notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["status", "created_at"], name: "index_edit_suggestions_on_status_and_created_at"
    t.index ["suggestable_type", "suggestable_id"], name: "index_edit_suggestions_on_suggestable"
    t.index ["user_id"], name: "index_edit_suggestions_on_user_id"
  end

  create_table "editorial_article_titles", force: :cascade do |t|
    t.integer "editorial_article_id", null: false
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.index ["editorial_article_id", "item_type", "item_id"], name: "index_editorial_article_titles_unique", unique: true
    t.index ["editorial_article_id"], name: "index_editorial_article_titles_on_editorial_article_id"
    t.index ["item_type", "item_id"], name: "index_editorial_article_titles_on_item"
  end

  create_table "editorial_articles", force: :cascade do |t|
    t.bigint "wordpress_id", null: false
    t.string "title", null: false
    t.text "excerpt"
    t.string "canonical_url", null: false
    t.string "image_url"
    t.datetime "published_at"
    t.datetime "source_modified_at", null: false
    t.datetime "checked_at", null: false
    t.boolean "published", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["checked_at"], name: "index_editorial_articles_on_checked_at"
    t.index ["wordpress_id"], name: "index_editorial_articles_on_wordpress_id", unique: true
  end

  create_table "editorial_sync_states", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "watermark"
    t.datetime "window_after"
    t.datetime "window_before"
    t.integer "next_page", default: 1, null: false
    t.integer "per_page"
    t.string "lease_token"
    t.datetime "lease_until"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_editorial_sync_states_on_name", unique: true
  end

  create_table "favorite_shelves", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "category", null: false
    t.json "picks", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "category"], name: "index_favorite_shelves_on_user_id_and_category", unique: true
    t.index ["user_id"], name: "index_favorite_shelves_on_user_id"
  end

  create_table "game_artwork_batches", force: :cascade do |t|
    t.integer "video_game_id", null: false
    t.string "state", default: "idle", null: false
    t.datetime "requested_at"
    t.string "failure_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["video_game_id"], name: "index_game_artwork_batches_on_video_game_id", unique: true
  end

  create_table "game_artworks", force: :cascade do |t|
    t.integer "video_game_id", null: false
    t.integer "library_item_id"
    t.string "kind", null: false
    t.string "provider"
    t.string "source_url"
    t.string "author"
    t.string "attribution_url"
    t.string "platform"
    t.string "edition"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["library_item_id"], name: "index_game_artworks_on_library_item_id"
    t.index ["video_game_id"], name: "index_game_artworks_on_video_game_id"
  end

  create_table "game_copies", force: :cascade do |t|
    t.integer "library_item_id", null: false
    t.string "platform", null: false
    t.string "storefront"
    t.string "edition"
    t.string "ownership_status", default: "owned", null: false
    t.string "access_method", default: "digital", null: false
    t.date "purchase_date"
    t.decimal "purchase_price", precision: 12, scale: 2
    t.string "currency"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "steam_app_id"
    t.integer "imported_playtime_minutes"
    t.string "acquisition_source"
    t.boolean "gifted", default: false, null: false
    t.string "condition"
    t.string "region"
    t.index ["library_item_id", "steam_app_id"], name: "index_game_copies_on_library_item_id_and_steam_app_id", unique: true
    t.index ["library_item_id"], name: "index_game_copies_on_library_item_id"
  end

  create_table "game_external_ids", force: :cascade do |t|
    t.integer "video_game_id", null: false
    t.string "provider", null: false
    t.string "external_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["provider", "external_id"], name: "index_game_external_ids_on_provider_and_external_id", unique: true
    t.index ["video_game_id"], name: "index_game_external_ids_on_video_game_id"
  end

  create_table "game_journal_entries", force: :cascade do |t|
    t.integer "library_item_id", null: false
    t.text "body", null: false
    t.boolean "spoiler", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["library_item_id"], name: "index_game_journal_entries_on_library_item_id"
  end

  create_table "game_library_views", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", null: false
    t.json "filters", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "name"], name: "index_game_library_views_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_game_library_views_on_user_id"
  end

  create_table "game_milestones", force: :cascade do |t|
    t.integer "library_item_id", null: false
    t.integer "game_playthrough_id"
    t.string "title", null: false
    t.text "description"
    t.datetime "completed_at"
    t.boolean "spoiler", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_playthrough_id"], name: "index_game_milestones_on_game_playthrough_id"
    t.index ["library_item_id"], name: "index_game_milestones_on_library_item_id"
  end

  create_table "game_playthroughs", force: :cascade do |t|
    t.integer "library_item_id", null: false
    t.string "platform"
    t.string "status", default: "backlog", null: false
    t.string "difficulty"
    t.string "route"
    t.integer "progress", default: 0, null: false
    t.date "started_on"
    t.date "completed_on"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["library_item_id"], name: "index_game_playthroughs_on_library_item_id"
  end

  create_table "game_sessions", force: :cascade do |t|
    t.integer "game_playthrough_id", null: false
    t.datetime "started_at", null: false
    t.datetime "ended_at", null: false
    t.text "notes"
    t.text "milestones"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "enjoyment"
    t.string "mood"
    t.integer "progress"
    t.index ["game_playthrough_id"], name: "index_game_sessions_on_game_playthrough_id"
  end

  create_table "library_items", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.boolean "is_collected"
    t.boolean "in_backlog"
    t.string "rating"
    t.text "review"
    t.boolean "consumed"
    t.date "consumed_at"
    t.boolean "is_public"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "owned_physically", default: false, null: false
    t.string "owned_physically_format"
    t.boolean "owned_digitally", default: false, null: false
    t.string "owned_digitally_format"
    t.boolean "game_favorite", default: false, null: false
    t.json "game_tags", default: [], null: false
    t.boolean "game_activity_public", default: false, null: false
    t.datetime "review_published_at"
    t.index ["created_at"], name: "index_library_items_on_created_at"
    t.index ["is_public", "review_published_at", "id"], name: "index_library_items_on_public_reviews"
    t.index ["item_type", "item_id"], name: "index_library_items_on_item"
    t.index ["user_id", "in_backlog", "created_at"], name: "index_library_items_on_user_id_and_in_backlog_and_created_at"
    t.index ["user_id", "is_collected", "created_at"], name: "index_library_items_on_user_id_and_is_collected_and_created_at"
    t.index ["user_id", "is_public", "item_type", "created_at"], name: "index_library_items_on_public_catalog"
    t.index ["user_id"], name: "index_library_items_on_user_id"
  end

  create_table "likes", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "likeable_type", null: false
    t.integer "likeable_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_likes_on_created_at"
    t.index ["likeable_type", "likeable_id"], name: "index_likes_on_likeable"
    t.index ["user_id", "likeable_type", "likeable_id"], name: "index_likes_on_user_id_and_likeable_type_and_likeable_id", unique: true
    t.index ["user_id"], name: "index_likes_on_user_id"
  end

  create_table "mastodon_oauth_applications", force: :cascade do |t|
    t.string "server", null: false
    t.string "client_id", null: false
    t.string "client_secret", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["server"], name: "index_mastodon_oauth_applications_on_server", unique: true
  end

  create_table "media_artwork_renditions", force: :cascade do |t|
    t.bigint "source_blob_id", null: false
    t.bigint "blob_id"
    t.integer "requested_width", null: false
    t.integer "requested_height", null: false
    t.integer "width"
    t.integer "height"
    t.string "state", default: "pending", null: false
    t.string "failure_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_blob_id", "requested_width", "requested_height"], name: "index_artwork_renditions_on_source_and_size", unique: true
  end

  create_table "media_artwork_sources", force: :cascade do |t|
    t.string "source_hash", null: false
    t.text "source_url", null: false
    t.integer "blob_id", null: false
    t.datetime "retrieved_at", null: false
    t.text "provenance"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["blob_id"], name: "index_media_artwork_sources_on_blob_id"
    t.index ["source_hash"], name: "index_media_artwork_sources_on_source_hash", unique: true
  end

  create_table "metadata_credits", force: :cascade do |t|
    t.integer "metadata_entity_id", null: false
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.string "role", null: false
    t.string "source", null: false
    t.integer "position", default: 0, null: false
    t.json "details", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_type", "item_id", "metadata_entity_id", "role", "source"], name: "idx_metadata_credit_identity", unique: true
    t.index ["item_type", "item_id"], name: "index_metadata_credits_on_item"
    t.index ["item_type", "metadata_entity_id"], name: "idx_credits_type_entity"
    t.index ["metadata_entity_id"], name: "index_metadata_credits_on_metadata_entity_id"
    t.index ["role", "item_type", "metadata_entity_id"], name: "idx_credits_role_type_entity"
    t.index ["role", "metadata_entity_id"], name: "index_metadata_credits_on_role_and_metadata_entity_id"
  end

  create_table "metadata_entities", force: :cascade do |t|
    t.string "kind", null: false
    t.string "name", null: false
    t.string "normalized_name", null: false
    t.string "identity_key", null: false
    t.string "slug", null: false
    t.json "aliases", default: [], null: false
    t.text "description"
    t.string "thumbnail_url"
    t.datetime "portrait_checked_at"
    t.json "portrait_metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["identity_key"], name: "index_metadata_entities_on_identity_key", unique: true
    t.index ["kind", "normalized_name"], name: "index_metadata_entities_on_kind_and_normalized_name"
    t.index ["normalized_name"], name: "index_metadata_entities_on_normalized_name"
  end

  create_table "metadata_identities", force: :cascade do |t|
    t.integer "metadata_entity_id", null: false
    t.string "provider", null: false
    t.string "external_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["metadata_entity_id"], name: "index_metadata_identities_on_metadata_entity_id"
    t.index ["provider", "external_id"], name: "index_metadata_identities_on_provider_and_external_id", unique: true
  end

  create_table "metadata_refreshes", force: :cascade do |t|
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.string "provider"
    t.string "state", default: "idle", null: false
    t.datetime "requested_at"
    t.datetime "succeeded_at"
    t.json "provider_values", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["item_type", "item_id"], name: "index_metadata_refreshes_on_item", unique: true
  end

  create_table "movies", force: :cascade do |t|
    t.string "title"
    t.string "director"
    t.integer "release_year"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "thumbnail_url"
    t.string "api_id"
    t.string "external_url"
    t.string "writer"
    t.text "actors"
    t.string "genre"
    t.json "metadata_credits_data", default: [], null: false
    t.json "metadata_details", default: {}, null: false
    t.index ["api_id"], name: "index_movies_on_api_id"
    t.index ["created_at"], name: "index_movies_on_created_at"
    t.index ["director"], name: "index_movies_on_director"
    t.index ["genre"], name: "index_movies_on_genre"
  end

  create_table "notifications", force: :cascade do |t|
    t.integer "recipient_id", null: false
    t.integer "actor_id", null: false
    t.string "notifiable_type", null: false
    t.integer "notifiable_id", null: false
    t.string "action"
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_id"], name: "index_notifications_on_actor_id"
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifications_on_notifiable"
    t.index ["recipient_id"], name: "index_notifications_on_recipient_id"
  end

  create_table "posts", force: :cascade do |t|
    t.integer "user_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_posts_on_user_id"
  end

  create_table "relationships", force: :cascade do |t|
    t.integer "follower_id"
    t.integer "followed_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_relationships_on_created_at"
    t.index ["followed_id"], name: "index_relationships_on_followed_id"
    t.index ["follower_id", "followed_id"], name: "index_relationships_on_follower_id_and_followed_id", unique: true
    t.index ["follower_id"], name: "index_relationships_on_follower_id"
  end

  create_table "remembered_devices", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "session_generation", null: false
    t.string "token_digest", null: false
    t.string "previous_token_digest"
    t.datetime "rotated_at"
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_remembered_devices_on_user_id"
  end

  create_table "shelf_catalog_identities", force: :cascade do |t|
    t.string "media_type", null: false
    t.string "identity_key", limit: 64, null: false
    t.text "provider_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["media_type", "identity_key"], name: "index_shelf_catalog_identities_on_media_type_and_identity_key", unique: true
  end

  create_table "shelf_collections", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "slug", null: false
    t.string "title", null: false
    t.string "description"
    t.json "picks", default: [], null: false
    t.json "presentation", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "allowed_media_types", default: [], null: false
    t.integer "preview_length", default: 5, null: false
    t.datetime "archived_at"
    t.index ["user_id", "slug"], name: "index_shelf_collections_on_user_id_and_slug", unique: true
    t.index ["user_id"], name: "index_shelf_collections_on_user_id"
  end

  create_table "steam_library_syncs", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "steam_id", null: false
    t.string "state", default: "never", null: false
    t.datetime "attempted_at"
    t.datetime "succeeded_at"
    t.integer "discovered", default: 0, null: false
    t.integer "imported", default: 0, null: false
    t.integer "updated", default: 0, null: false
    t.string "failure_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_steam_library_syncs_on_user_id", unique: true
  end

  create_table "tv_episodes", force: :cascade do |t|
    t.integer "tv_show_id", null: false
    t.string "name"
    t.integer "season"
    t.integer "episode"
    t.string "air_date"
    t.text "summary"
    t.string "thumbnail_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "watched", default: false, null: false
    t.date "watched_at"
    t.string "rating"
    t.text "review"
    t.json "credits", default: [], null: false
    t.json "metadata_details", default: {}, null: false
    t.string "provider_id"
    t.index ["created_at"], name: "index_tv_episodes_on_created_at"
    t.index ["tv_show_id"], name: "index_tv_episodes_on_tv_show_id"
  end

  create_table "tv_shows", force: :cascade do |t|
    t.string "title"
    t.string "network"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "thumbnail_url"
    t.string "api_id"
    t.string "external_url"
    t.string "director"
    t.string "writer"
    t.text "actors"
    t.string "genre"
    t.integer "release_year"
    t.json "metadata_credits_data", default: [], null: false
    t.json "metadata_details", default: {}, null: false
    t.index ["api_id"], name: "index_tv_shows_on_api_id"
    t.index ["created_at"], name: "index_tv_shows_on_created_at"
    t.index ["genre"], name: "index_tv_shows_on_genre"
    t.index ["release_year"], name: "index_tv_shows_on_release_year"
  end

  create_table "users", force: :cascade do |t|
    t.integer "session_generation", default: 0, null: false
    t.string "name"
    t.string "email"
    t.boolean "admin", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "confirmed_at"
    t.string "password_digest"
    t.text "private_key"
    t.text "public_key"
    t.string "bsky_handle"
    t.boolean "bsky_post_activity", default: false, null: false
    t.boolean "bsky_post_reviews", default: false, null: false
    t.string "bsky_message_activity_template"
    t.string "bsky_message_review_template"
    t.string "avatar_url"
    t.string "username"
    t.text "bio"
    t.date "birthday"
    t.boolean "notify_email_likes", default: true
    t.boolean "notify_push_likes", default: true
    t.boolean "notify_email_follows", default: true
    t.boolean "notify_push_follows", default: true
    t.boolean "notify_email_comments", default: true
    t.boolean "notify_push_comments", default: true
    t.boolean "notify_email_posts", default: true
    t.boolean "notify_push_posts", default: true
    t.string "mastodon_server"
    t.string "mastodon_uid"
    t.string "mastodon_access_token"
    t.string "mastodon_refresh_token"
    t.boolean "mastodon_post_activity", default: false, null: false
    t.boolean "mastodon_post_reviews", default: false, null: false
    t.string "mastodon_message_activity_template"
    t.string "mastodon_message_review_template"
    t.string "bsky_access_token"
    t.string "bsky_refresh_token"
    t.string "bsky_did"
    t.boolean "bsky_post_reviews_only"
    t.text "bsky_custom_message"
    t.string "theme", default: "os", null: false
    t.boolean "notify_email_borrows", default: true, null: false
    t.string "accent_theme", default: "violet", null: false
    t.string "content_density", default: "comfortable", null: false
    t.string "media_layout", default: "covers", null: false
    t.boolean "reduce_effects", default: false, null: false
    t.string "profile_accent", default: "violet", null: false
    t.string "profile_header", default: "linen", null: false
    t.datetime "metadata_requested_at"
    t.string "shelf_headline"
    t.string "seasonal_theme", default: "off", null: false
    t.json "shelf_presentation", default: {}, null: false
    t.text "bsky_dpop_key"
    t.index ["created_at"], name: "index_users_on_created_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "video_games", force: :cascade do |t|
    t.string "title", null: false
    t.string "developer"
    t.string "publisher"
    t.string "platform"
    t.integer "release_year"
    t.string "thumbnail_url"
    t.string "api_id"
    t.string "external_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "game_type", default: "unknown", null: false
    t.text "synopsis"
    t.json "metadata_details", default: {}, null: false
    t.json "metadata_credits_data", default: [], null: false
    t.index ["api_id"], name: "index_video_games_on_api_id"
    t.index ["created_at"], name: "index_video_games_on_created_at"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "activities", "users", on_delete: :cascade
  add_foreign_key "album_tracks", "albums"
  add_foreign_key "book_chapter_completions", "book_chapters"
  add_foreign_key "book_chapter_completions", "book_reading_passes"
  add_foreign_key "book_chapters", "book_editions"
  add_foreign_key "book_editions", "books"
  add_foreign_key "book_reading_passes", "book_editions"
  add_foreign_key "book_reading_passes", "library_items"
  add_foreign_key "borrow_requests", "library_items", on_delete: :cascade
  add_foreign_key "borrow_requests", "users", column: "borrower_id", on_delete: :cascade
  add_foreign_key "borrow_requests", "users", column: "lender_id", on_delete: :cascade
  add_foreign_key "comic_issues", "comics", on_delete: :cascade
  add_foreign_key "comments", "users", on_delete: :cascade
  add_foreign_key "consumption_pass_entries", "consumption_passes"
  add_foreign_key "consumption_passes", "library_items"
  add_foreign_key "edit_suggestions", "users"
  add_foreign_key "editorial_article_titles", "editorial_articles"
  add_foreign_key "favorite_shelves", "users"
  add_foreign_key "game_artwork_batches", "video_games"
  add_foreign_key "game_artworks", "library_items"
  add_foreign_key "game_artworks", "video_games"
  add_foreign_key "game_copies", "library_items"
  add_foreign_key "game_external_ids", "video_games"
  add_foreign_key "game_journal_entries", "library_items"
  add_foreign_key "game_library_views", "users"
  add_foreign_key "game_milestones", "game_playthroughs"
  add_foreign_key "game_milestones", "library_items"
  add_foreign_key "game_playthroughs", "library_items"
  add_foreign_key "game_sessions", "game_playthroughs"
  add_foreign_key "library_items", "users"
  add_foreign_key "likes", "users", on_delete: :cascade
  add_foreign_key "media_artwork_renditions", "active_storage_blobs", column: "blob_id", on_delete: :cascade
  add_foreign_key "media_artwork_renditions", "active_storage_blobs", column: "source_blob_id", on_delete: :cascade
  add_foreign_key "media_artwork_sources", "active_storage_blobs", column: "blob_id", on_delete: :cascade
  add_foreign_key "metadata_credits", "metadata_entities"
  add_foreign_key "metadata_identities", "metadata_entities"
  add_foreign_key "posts", "users"
  add_foreign_key "remembered_devices", "users"
  add_foreign_key "shelf_collections", "users", on_delete: :cascade
  add_foreign_key "steam_library_syncs", "users"
  add_foreign_key "tv_episodes", "tv_shows", on_delete: :cascade
end
