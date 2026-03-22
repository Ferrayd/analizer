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

ActiveRecord::Schema[7.2].define(version: 2026_03_22_133709) do
  create_table "data_records", force: :cascade do |t|
    t.integer "region_id", null: false
    t.date "record_date"
    t.integer "loaded_count", default: 0
    t.integer "ballot_not_count", default: 0
    t.integer "numeric_value_count", default: 0
    t.integer "upload_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["region_id"], name: "index_data_records_on_region_id"
    t.index ["upload_id"], name: "index_data_records_on_upload_id"
  end

  create_table "regions", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_regions_on_code", unique: true
  end

  create_table "uploads", force: :cascade do |t|
    t.date "vote_date", null: false
    t.datetime "processed_at"
    t.string "file_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "week_data", force: :cascade do |t|
    t.integer "region_id", null: false
    t.date "start_of_week"
    t.date "end_of_week"
    t.integer "total_loaded_count", default: 0
    t.integer "total_ballot_not_count", default: 0
    t.integer "total_numeric_value_count", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["region_id"], name: "index_week_data_on_region_id"
  end

  add_foreign_key "data_records", "regions"
  add_foreign_key "data_records", "uploads"
  add_foreign_key "week_data", "regions"
end
