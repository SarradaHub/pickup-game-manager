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

ActiveRecord::Schema[8.1].define(version: 2026_12_17_190100) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "athlete_matches", force: :cascade do |t|
    t.bigint "athlete_id", null: false
    t.datetime "created_at", null: false
    t.bigint "match_id", null: false
    t.datetime "updated_at", null: false
    t.index ["athlete_id"], name: "index_athlete_matches_on_athlete_id"
    t.index ["match_id"], name: "index_athlete_matches_on_match_id"
  end

  create_table "athletes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.string "name"
    t.bigint "phone"
    t.datetime "updated_at", null: false
  end

  create_table "expenses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date"
    t.string "description"
    t.integer "quantity"
    t.string "type"
    t.float "unit_value"
    t.datetime "updated_at", null: false
  end

  create_table "financial_settings", force: :cascade do |t|
    t.decimal "bbq_per_person", precision: 10, scale: 2, default: "80.0", null: false
    t.decimal "cost_per_match", precision: 10, scale: 2, default: "80.0", null: false
    t.datetime "created_at", null: false
    t.bigint "daily_category_id"
    t.decimal "daily_fee", precision: 10, scale: 2, default: "15.0", null: false
    t.decimal "daily_registration", precision: 10, scale: 2, default: "100.0", null: false
    t.bigint "friendly_category_id"
    t.decimal "friendly_fee", precision: 10, scale: 2, default: "15.0", null: false
    t.decimal "goalkeeper_extra", precision: 10, scale: 2, default: "80.0", null: false
    t.integer "goalkeepers_per_team", default: 1, null: false
    t.integer "line_per_team", default: 8, null: false
    t.integer "matches_per_event", default: 10, null: false
    t.bigint "monthly_category_id"
    t.decimal "monthly_fee", precision: 10, scale: 2, default: "35.0", null: false
    t.decimal "monthly_registration", precision: 10, scale: 2, default: "50.0", null: false
    t.integer "months_per_quarter", default: 3, null: false
    t.decimal "prize_economic", precision: 10, scale: 2, default: "80.0", null: false
    t.decimal "prize_maximum", precision: 10, scale: 2, default: "400.0", null: false
    t.decimal "prize_medium", precision: 10, scale: 2, default: "240.0", null: false
    t.decimal "rent", precision: 10, scale: 2, default: "650.0", null: false
    t.datetime "updated_at", null: false
    t.integer "weekend_floor", default: 15, null: false
    t.integer "weekends_per_month", default: 4, null: false
    t.index ["daily_category_id"], name: "index_financial_settings_on_daily_category_id"
    t.index ["friendly_category_id"], name: "index_financial_settings_on_friendly_category_id"
    t.index ["monthly_category_id"], name: "index_financial_settings_on_monthly_category_id"
  end

  create_table "incomes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date"
    t.bigint "transaction_category_id", null: false
    t.float "unit_value"
    t.datetime "updated_at", null: false
    t.index ["transaction_category_id"], name: "index_incomes_on_transaction_category_id"
  end

  create_table "matches", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date"
    t.string "location"
    t.datetime "updated_at", null: false
  end

  create_table "payments", force: :cascade do |t|
    t.float "amount"
    t.bigint "athlete_id", null: false
    t.datetime "created_at", null: false
    t.date "date"
    t.text "description"
    t.bigint "match_id", null: false
    t.string "status"
    t.bigint "transaction_category_id", null: false
    t.datetime "updated_at", null: false
    t.index ["athlete_id"], name: "index_payments_on_athlete_id"
    t.index ["match_id"], name: "index_payments_on_match_id"
    t.index ["transaction_category_id"], name: "index_payments_on_transaction_category_id"
  end

  create_table "planned_event_costs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.string "kind", null: false
    t.bigint "planned_event_id", null: false
    t.integer "quantity", default: 1, null: false
    t.decimal "unit_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "updated_at", null: false
    t.index ["planned_event_id"], name: "index_planned_event_costs_on_planned_event_id"
  end

  create_table "planned_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "daily_registration", precision: 10, scale: 2, default: "100.0", null: false
    t.date "date", null: false
    t.integer "goalkeepers_per_team", default: 1, null: false
    t.integer "line_per_team", default: 8, null: false
    t.decimal "monthly_registration", precision: 10, scale: 2, default: "50.0", null: false
    t.string "name", null: false
    t.string "prize_tier", default: "medium", null: false
    t.integer "teams", default: 5, null: false
    t.datetime "updated_at", null: false
    t.index ["date"], name: "index_planned_events_on_date"
  end

  create_table "transaction_categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_transaction_categories_on_name", unique: true
  end

  add_foreign_key "athlete_matches", "athletes"
  add_foreign_key "athlete_matches", "matches"
  add_foreign_key "financial_settings", "transaction_categories", column: "daily_category_id"
  add_foreign_key "financial_settings", "transaction_categories", column: "friendly_category_id"
  add_foreign_key "financial_settings", "transaction_categories", column: "monthly_category_id"
  add_foreign_key "incomes", "transaction_categories"
  add_foreign_key "payments", "athletes"
  add_foreign_key "payments", "matches"
  add_foreign_key "payments", "transaction_categories"
  add_foreign_key "planned_event_costs", "planned_events"
end
