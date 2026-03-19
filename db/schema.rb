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

ActiveRecord::Schema[8.1].define(version: 2026_03_18_200347) do
  create_table "dealers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "dealership_name", null: false
    t.string "email", null: false
    t.text "google_access_token"
    t.string "google_account_id"
    t.string "google_location_id"
    t.text "google_refresh_token"
    t.datetime "updated_at", null: false
  end

  create_table "pending_reviews", force: :cascade do |t|
    t.string "approval_token", null: false
    t.datetime "created_at", null: false
    t.integer "dealer_id", null: false
    t.text "draft_response", null: false
    t.datetime "email_sent_at"
    t.datetime "posted_at"
    t.string "review_id", null: false
    t.text "review_text"
    t.string "reviewer_name"
    t.integer "star_rating"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["approval_token"], name: "index_pending_reviews_on_approval_token", unique: true
    t.index ["dealer_id"], name: "index_pending_reviews_on_dealer_id"
    t.index ["review_id"], name: "index_pending_reviews_on_review_id", unique: true
  end

  add_foreign_key "pending_reviews", "dealers"
end
