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

ActiveRecord::Schema[8.1].define(version: 2026_02_28_000007) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"

  create_table "aligned_pairs", force: :cascade do |t|
    t.bigint "alignment_id", null: false
    t.string "alignment_type", null: false
    t.datetime "created_at", null: false
    t.integer "position", null: false
    t.virtual "search_vector", type: :tsvector, as: "to_tsvector('simple'::regconfig, ((COALESCE(text_from, ''::text) || ' '::text) || COALESCE(text_to, ''::text)))", stored: true
    t.text "text_from", null: false
    t.text "text_to", null: false
    t.datetime "updated_at", null: false
    t.index ["alignment_id", "position"], name: "index_aligned_pairs_on_alignment_id_and_position", unique: true
    t.index ["alignment_id"], name: "index_aligned_pairs_on_alignment_id"
    t.index ["search_vector"], name: "index_aligned_pairs_on_search_vector", using: :gin
    t.index ["text_from"], name: "index_aligned_pairs_on_text_from_trigram", opclass: :gin_trgm_ops, using: :gin
    t.index ["text_to"], name: "index_aligned_pairs_on_text_to_trigram", opclass: :gin_trgm_ops, using: :gin
  end

  create_table "alignments", force: :cascade do |t|
    t.integer "aligned_pairs_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.bigint "document_from_id", null: false
    t.bigint "document_to_id", null: false
    t.string "lang_from", null: false
    t.string "lang_to", null: false
    t.jsonb "metadata", default: {}
    t.string "model_info"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["document_from_id"], name: "index_alignments_on_document_from_id"
    t.index ["document_to_id"], name: "index_alignments_on_document_to_id"
  end

  create_table "documents", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "lang", null: false
    t.string "name", null: false
    t.text "raw_content"
    t.integer "sentences_count", default: 0, null: false
    t.datetime "updated_at", null: false
  end

  create_table "pair_revisions", force: :cascade do |t|
    t.bigint "aligned_pair_id", null: false
    t.string "alignment_type_was"
    t.string "change_reason"
    t.datetime "created_at", null: false
    t.text "text_from_was"
    t.text "text_to_was"
    t.datetime "updated_at", null: false
    t.index ["aligned_pair_id"], name: "index_pair_revisions_on_aligned_pair_id"
  end

  create_table "pair_sentences", force: :cascade do |t|
    t.bigint "aligned_pair_id", null: false
    t.datetime "created_at", null: false
    t.string "direction", null: false
    t.integer "ordinal", default: 0, null: false
    t.bigint "sentence_id", null: false
    t.datetime "updated_at", null: false
    t.index ["aligned_pair_id", "direction", "ordinal"], name: "index_pair_sentences_on_pair_direction_ordinal", unique: true
    t.index ["aligned_pair_id"], name: "index_pair_sentences_on_aligned_pair_id"
    t.index ["sentence_id"], name: "index_pair_sentences_on_sentence_id"
  end

  create_table "sentences", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "document_id", null: false
    t.integer "position", null: false
    t.text "text", null: false
    t.datetime "updated_at", null: false
    t.index ["document_id", "position"], name: "index_sentences_on_document_id_and_position", unique: true
    t.index ["document_id"], name: "index_sentences_on_document_id"
  end

  add_foreign_key "aligned_pairs", "alignments"
  add_foreign_key "alignments", "documents", column: "document_from_id"
  add_foreign_key "alignments", "documents", column: "document_to_id"
  add_foreign_key "pair_revisions", "aligned_pairs"
  add_foreign_key "pair_sentences", "aligned_pairs"
  add_foreign_key "pair_sentences", "sentences"
  add_foreign_key "sentences", "documents"
end
