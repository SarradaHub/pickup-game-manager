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

ActiveRecord::Schema[8.1].define(version: 2026_12_28_153000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "attendances", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "session_id", null: false
    t.uuid "person_id", null: false
    t.text "role", default: "line", null: false
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.timestamptz "updated_at", default: -> { "now()" }, null: false
    t.index ["person_id"], name: "attendances_person_id_idx"
    t.index ["session_id", "person_id"], name: "attendances_session_id_person_id_key", unique: true
    t.check_constraint "role = ANY (ARRAY['line'::text, 'goalkeeper'::text])", name: "attendances_role_check"
  end

  create_table "expenses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "type"
    t.string "description"
    t.float "unit_value"
    t.date "date"
    t.integer "quantity"
  end

  create_table "financial_settings", force: :cascade do |t|
    t.decimal "rent", precision: 10, scale: 2, default: "650.0", null: false
    t.decimal "monthly_fee", precision: 10, scale: 2, default: "35.0", null: false
    t.decimal "daily_fee", precision: 10, scale: 2, default: "15.0", null: false
    t.decimal "friendly_fee", precision: 10, scale: 2, default: "15.0", null: false
    t.integer "weekend_floor", default: 15, null: false
    t.integer "weekends_per_month", default: 4, null: false
    t.integer "months_per_quarter", default: 3, null: false
    t.decimal "monthly_registration", precision: 10, scale: 2, default: "50.0", null: false
    t.decimal "daily_registration", precision: 10, scale: 2, default: "100.0", null: false
    t.decimal "prize_economic", precision: 10, scale: 2, default: "80.0", null: false
    t.decimal "prize_medium", precision: 10, scale: 2, default: "240.0", null: false
    t.decimal "prize_maximum", precision: 10, scale: 2, default: "400.0", null: false
    t.decimal "cost_per_match", precision: 10, scale: 2, default: "80.0", null: false
    t.integer "matches_per_event", default: 10, null: false
    t.decimal "bbq_per_person", precision: 10, scale: 2, default: "80.0", null: false
    t.decimal "goalkeeper_extra", precision: 10, scale: 2, default: "80.0", null: false
    t.integer "line_per_team", default: 8, null: false
    t.integer "goalkeepers_per_team", default: 1, null: false
    t.bigint "monthly_category_id"
    t.bigint "daily_category_id"
    t.bigint "friendly_category_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "daily_charges_started_at"
    t.integer "mensalista_percent", default: 40, null: false
    t.integer "event_teams_min", default: 4, null: false
    t.integer "event_teams_max", default: 6, null: false
    t.integer "projection_months", default: 6, null: false
    t.integer "cash_flow_months", default: 6, null: false
    t.integer "cash_flow_years", default: 3, null: false
    t.integer "capacity_min", default: 6, null: false
    t.integer "capacity_max", default: 30, null: false
    t.integer "friendly_teams", default: 2, null: false
    t.integer "friendly_players_per_team", default: 6, null: false
    t.integer "max_discount_percent", default: 40, null: false
    t.text "match_formats", default: "Society 7×7\nFutsal 5×5\nCampo 11×11", null: false
    t.index ["daily_category_id"], name: "index_financial_settings_on_daily_category_id"
    t.index ["friendly_category_id"], name: "index_financial_settings_on_friendly_category_id"
    t.index ["monthly_category_id"], name: "index_financial_settings_on_monthly_category_id"
  end

  create_table "goalkeepers", primary_key: "person_id", id: :uuid, default: nil, force: :cascade do |t|
    t.boolean "goalkeeper_only", default: false, null: false
    t.boolean "prefer_goalkeeper", default: false, null: false
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.timestamptz "updated_at", default: -> { "now()" }, null: false
  end

  create_table "incomes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.float "unit_value"
    t.date "date"
    t.bigint "transaction_category_id", null: false
    t.index ["transaction_category_id"], name: "index_incomes_on_transaction_category_id"
  end

  create_table "payment_waivers", force: :cascade do |t|
    t.uuid "person_id", null: false
    t.date "billing_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["person_id", "billing_on"], name: "index_payment_waivers_on_person_id_and_billing_on", unique: true
  end

  create_table "payments", force: :cascade do |t|
    t.date "date"
    t.string "status"
    t.text "description"
    t.float "amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "transaction_category_id", null: false
    t.uuid "person_id", null: false
    t.uuid "session_id"
    t.boolean "auto_generated", default: false, null: false
    t.date "billing_on"
    t.index ["person_id", "billing_on"], name: "index_payments_on_auto_daily_charge", unique: true, where: "auto_generated"
    t.index ["person_id", "date"], name: "index_payments_on_person_id_and_date"
    t.index ["person_id"], name: "index_payments_on_person_id"
    t.index ["session_id"], name: "index_payments_on_session_id"
    t.index ["transaction_category_id"], name: "index_payments_on_transaction_category_id"
  end

  create_table "people", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "name", null: false
    t.timestamptz "joined_at", default: -> { "now()" }, null: false
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.timestamptz "updated_at", default: -> { "now()" }, null: false
  end

  create_table "person_profiles", primary_key: "person_id", id: :uuid, default: nil, force: :cascade do |t|
    t.text "phone"
    t.date "date_of_birth"
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.timestamptz "updated_at", default: -> { "now()" }, null: false
  end

  create_table "planned_event_costs", force: :cascade do |t|
    t.bigint "planned_event_id", null: false
    t.string "kind", null: false
    t.string "description"
    t.integer "quantity", default: 1, null: false
    t.decimal "unit_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["planned_event_id"], name: "index_planned_event_costs_on_planned_event_id"
  end

  create_table "planned_events", force: :cascade do |t|
    t.string "name", null: false
    t.date "date", null: false
    t.integer "teams", default: 5, null: false
    t.integer "line_per_team", default: 8, null: false
    t.integer "goalkeepers_per_team", default: 1, null: false
    t.string "prize_tier", default: "medium", null: false
    t.decimal "monthly_registration", precision: 10, scale: 2, default: "50.0", null: false
    t.decimal "daily_registration", precision: 10, scale: 2, default: "100.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "mensalista_percent", default: 40, null: false
    t.index ["date"], name: "index_planned_events_on_date"
  end

  create_table "sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.date "played_on", null: false
    t.text "location", null: false
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.timestamptz "updated_at", default: -> { "now()" }, null: false
    t.text "title"
    t.time "starts_at"
    t.integer "capacity"
    t.decimal "court_cost", precision: 10, scale: 2
    t.text "status", default: "scheduled", null: false
    t.text "format"
    t.index ["played_on", "location"], name: "sessions_played_on_location_key", unique: true
    t.check_constraint "capacity IS NULL OR capacity > 0", name: "sessions_capacity_check"
    t.check_constraint "court_cost IS NULL OR court_cost >= 0::numeric", name: "sessions_court_cost_check"
    t.check_constraint "status = ANY (ARRAY['scheduled'::text, 'played'::text, 'cancelled'::text])", name: "sessions_status_check"
  end

  create_table "solid_cable_messages", force: :cascade do |t|
    t.binary "channel", null: false
    t.binary "payload", null: false
    t.datetime "created_at", null: false
    t.bigint "channel_hash", null: false
    t.index ["channel_hash"], name: "index_solid_cable_messages_on_channel_hash"
    t.index ["created_at"], name: "index_solid_cable_messages_on_created_at"
  end

  create_table "solid_cache_entries", force: :cascade do |t|
    t.binary "key", null: false
    t.binary "value", null: false
    t.datetime "created_at", null: false
    t.bigint "key_hash", null: false
    t.integer "byte_size", null: false
    t.index ["byte_size"], name: "index_solid_cache_entries_on_byte_size"
    t.index ["key_hash", "byte_size"], name: "index_solid_cache_entries_on_key_hash_and_byte_size"
    t.index ["key_hash"], name: "index_solid_cache_entries_on_key_hash", unique: true
  end

  create_table "solid_queue_batch_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "batch_id", null: false
    t.datetime "created_at", null: false
    t.index ["batch_id"], name: "index_solid_queue_batch_executions_on_batch_id"
    t.index ["job_id"], name: "index_solid_queue_batch_executions_on_job_id", unique: true
  end

  create_table "solid_queue_batches", force: :cascade do |t|
    t.string "active_job_batch_id"
    t.string "description"
    t.text "on_finish"
    t.text "on_success"
    t.text "on_failure"
    t.text "metadata"
    t.integer "total_jobs", default: 0, null: false
    t.integer "completed_jobs", default: 0, null: false
    t.integer "failed_jobs", default: 0, null: false
    t.datetime "enqueued_at"
    t.datetime "finished_at"
    t.datetime "failed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active_job_batch_id"], name: "index_solid_queue_batches_on_active_job_batch_id", unique: true
    t.index ["finished_at"], name: "index_solid_queue_batches_on_finished_at"
  end

  create_table "solid_queue_blocked_executions", force: :cascade do |t|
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

  create_table "solid_queue_claimed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "process_id"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_claimed_executions_on_job_id", unique: true
    t.index ["process_id", "job_id"], name: "index_solid_queue_claimed_executions_on_process_id_and_job_id"
  end

  create_table "solid_queue_failed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.text "error"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_failed_executions_on_job_id", unique: true
  end

  create_table "solid_queue_jobs", force: :cascade do |t|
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
    t.bigint "batch_id"
    t.index ["active_job_id"], name: "index_solid_queue_jobs_on_active_job_id"
    t.index ["batch_id"], name: "index_solid_queue_jobs_on_batch_id"
    t.index ["class_name"], name: "index_solid_queue_jobs_on_class_name"
    t.index ["finished_at"], name: "index_solid_queue_jobs_on_finished_at"
    t.index ["queue_name", "finished_at"], name: "index_solid_queue_jobs_for_filtering"
    t.index ["scheduled_at", "finished_at"], name: "index_solid_queue_jobs_for_alerting"
  end

  create_table "solid_queue_pauses", force: :cascade do |t|
    t.string "queue_name", null: false
    t.datetime "created_at", null: false
    t.index ["queue_name"], name: "index_solid_queue_pauses_on_queue_name", unique: true
  end

  create_table "solid_queue_processes", force: :cascade do |t|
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

  create_table "solid_queue_ready_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_ready_executions_on_job_id", unique: true
    t.index ["priority", "job_id"], name: "index_solid_queue_poll_all"
    t.index ["queue_name", "priority", "job_id"], name: "index_solid_queue_poll_by_queue"
  end

  create_table "solid_queue_recurring_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "task_key", null: false
    t.datetime "run_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_recurring_executions_on_job_id", unique: true
    t.index ["task_key", "run_at"], name: "index_solid_queue_recurring_executions_on_task_key_and_run_at", unique: true
  end

  create_table "solid_queue_recurring_tasks", force: :cascade do |t|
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

  create_table "solid_queue_scheduled_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "scheduled_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_scheduled_executions_on_job_id", unique: true
    t.index ["scheduled_at", "priority", "job_id"], name: "index_solid_queue_dispatch_all"
  end

  create_table "solid_queue_semaphores", force: :cascade do |t|
    t.string "key", null: false
    t.integer "value", default: 1, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_solid_queue_semaphores_on_expires_at"
    t.index ["key", "value"], name: "index_solid_queue_semaphores_on_key_and_value"
    t.index ["key"], name: "index_solid_queue_semaphores_on_key", unique: true
  end

  create_table "transaction_categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", null: false
    t.text "description"
    t.index ["name"], name: "index_transaction_categories_on_name", unique: true
  end

  add_foreign_key "attendances", "people", on_delete: :cascade
  add_foreign_key "attendances", "sessions", on_delete: :cascade
  add_foreign_key "financial_settings", "transaction_categories", column: "daily_category_id"
  add_foreign_key "financial_settings", "transaction_categories", column: "friendly_category_id"
  add_foreign_key "financial_settings", "transaction_categories", column: "monthly_category_id"
  add_foreign_key "goalkeepers", "people", on_delete: :cascade
  add_foreign_key "incomes", "transaction_categories"
  add_foreign_key "payment_waivers", "people", on_delete: :cascade
  add_foreign_key "payments", "people"
  add_foreign_key "payments", "sessions"
  add_foreign_key "payments", "transaction_categories"
  add_foreign_key "person_profiles", "people", on_delete: :cascade
  add_foreign_key "planned_event_costs", "planned_events"
  add_foreign_key "solid_queue_batch_executions", "solid_queue_batches", column: "batch_id", on_delete: :cascade
  add_foreign_key "solid_queue_batch_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_blocked_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_claimed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_failed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_ready_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_recurring_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_scheduled_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
end
