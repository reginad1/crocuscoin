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

ActiveRecord::Schema[8.1].define(version: 2026_10_19_173727) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "balance_adjustments", force: :cascade do |t|
    t.bigint "household_id", null: false
    t.bigint "debt_id", null: false
    t.bigint "user_id"
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.decimal "balance_after", precision: 12, scale: 2, null: false
    t.text "note"
    t.date "occurred_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["debt_id"], name: "index_balance_adjustments_on_debt_id"
    t.index ["household_id"], name: "index_balance_adjustments_on_household_id"
    t.index ["user_id"], name: "index_balance_adjustments_on_user_id"
  end

  create_table "contributions", force: :cascade do |t|
    t.bigint "household_id", null: false
    t.string "contributable_type", null: false
    t.bigint "contributable_id", null: false
    t.bigint "user_id"
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.decimal "interest_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.date "paid_on", null: false
    t.string "source", default: "manual", null: false
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contributable_type", "contributable_id"], name: "index_contributions_on_contributable"
    t.index ["household_id", "paid_on"], name: "index_contributions_on_household_id_and_paid_on"
    t.index ["household_id"], name: "index_contributions_on_household_id"
    t.index ["user_id"], name: "index_contributions_on_user_id"
  end

  create_table "debts", force: :cascade do |t|
    t.bigint "household_id", null: false
    t.string "name", null: false
    t.string "kind", default: "other", null: false
    t.decimal "starting_balance", precision: 12, scale: 2, null: false
    t.decimal "current_balance", precision: 12, scale: 2, null: false
    t.decimal "interest_rate", precision: 6, scale: 3, default: "0.0", null: false
    t.decimal "min_monthly_payment", precision: 12, scale: 2
    t.decimal "planned_monthly_payment", precision: 12, scale: 2
    t.integer "due_day"
    t.decimal "credit_limit", precision: 12, scale: 2
    t.string "status", default: "active", null: false
    t.string "payment_mode", default: "manual", null: false
    t.date "paid_off_on"
    t.integer "priority"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "last_auto_logged_on"
    t.boolean "focused", default: false, null: false
    t.boolean "roll_payment_on_payoff", default: true, null: false
    t.index ["household_id", "focused"], name: "index_debts_on_household_id_and_focused"
    t.index ["household_id", "status"], name: "index_debts_on_household_id_and_status"
    t.index ["household_id"], name: "index_debts_on_household_id"
  end

  create_table "households", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "strategy", default: "snowball", null: false
    t.integer "focus_count", default: 3, null: false
    t.decimal "extra_monthly_payment", precision: 12, scale: 2, default: "0.0", null: false
  end

  create_table "invitations", force: :cascade do |t|
    t.bigint "household_id", null: false
    t.bigint "invited_by_id", null: false
    t.string "token", null: false
    t.string "email", null: false
    t.datetime "expires_at", null: false
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["household_id"], name: "index_invitations_on_household_id"
    t.index ["invited_by_id"], name: "index_invitations_on_invited_by_id"
    t.index ["token"], name: "index_invitations_on_token", unique: true
  end

  create_table "savings_goals", force: :cascade do |t|
    t.bigint "household_id", null: false
    t.string "name", null: false
    t.decimal "goal_amount", precision: 12, scale: 2, null: false
    t.decimal "current_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "monthly_contribution", precision: 12, scale: 2
    t.integer "due_day"
    t.decimal "interest_rate", precision: 6, scale: 3, default: "0.0", null: false
    t.string "status", default: "active", null: false
    t.string "payment_mode", default: "manual", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["household_id", "status"], name: "index_savings_goals_on_household_id_and_status"
    t.index ["household_id"], name: "index_savings_goals_on_household_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "provider", null: false
    t.string "uid", null: false
    t.string "email", null: false
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "household_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["household_id"], name: "index_users_on_household_id"
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
  end

  add_foreign_key "balance_adjustments", "debts"
  add_foreign_key "balance_adjustments", "households"
  add_foreign_key "balance_adjustments", "users"
  add_foreign_key "contributions", "households"
  add_foreign_key "contributions", "users"
  add_foreign_key "debts", "households"
  add_foreign_key "invitations", "households"
  add_foreign_key "invitations", "users", column: "invited_by_id"
  add_foreign_key "savings_goals", "households"
  add_foreign_key "users", "households"
end
