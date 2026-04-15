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

ActiveRecord::Schema[8.1].define(version: 2026_04_15_084946) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "audit_logs", force: :cascade do |t|
    t.string "action"
    t.jsonb "changes_data"
    t.bigint "clinic_id", null: false
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.integer "resource_id"
    t.string "resource_type"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["clinic_id"], name: "index_audit_logs_on_clinic_id"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "clinic_working_hours", force: :cascade do |t|
    t.bigint "clinic_id", null: false
    t.time "close_time"
    t.datetime "created_at", null: false
    t.integer "day_of_week"
    t.datetime "deleted_at"
    t.boolean "is_closed"
    t.time "open_time"
    t.datetime "updated_at", null: false
    t.index ["clinic_id"], name: "index_clinic_working_hours_on_clinic_id"
  end

  create_table "clinics", force: :cascade do |t|
    t.string "address"
    t.string "city"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.text "description"
    t.string "email"
    t.string "logo"
    t.string "name"
    t.string "phone"
    t.jsonb "settings"
    t.string "slug"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_clinics_on_deleted_at"
    t.index ["name"], name: "index_clinics_on_name"
    t.index ["slug"], name: "index_clinics_on_slug", unique: true
  end

  create_table "departments", force: :cascade do |t|
    t.bigint "clinic_id", null: false
    t.string "code"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.text "description"
    t.string "name"
    t.integer "status"
    t.datetime "updated_at", null: false
    t.index ["clinic_id"], name: "index_departments_on_clinic_id"
    t.index ["deleted_at"], name: "index_departments_on_deleted_at"
  end

  create_table "doctor_profiles", force: :cascade do |t|
    t.text "bio"
    t.bigint "clinic_id", null: false
    t.decimal "consultation_fee"
    t.datetime "created_at", null: false
    t.bigint "department_id"
    t.text "education"
    t.string "license_number"
    t.string "specialization"
    t.integer "status"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.integer "years_of_experience"
    t.index ["clinic_id"], name: "index_doctor_profiles_on_clinic_id"
    t.index ["department_id"], name: "index_doctor_profiles_on_department_id"
    t.index ["license_number"], name: "index_doctor_profiles_on_license_number", unique: true
    t.index ["specialization"], name: "index_doctor_profiles_on_specialization"
    t.index ["status"], name: "index_doctor_profiles_on_status"
    t.index ["user_id"], name: "index_doctor_profiles_on_user_id"
  end

  create_table "jwt_denylists", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "exp", null: false
    t.string "jti", null: false
    t.datetime "updated_at", null: false
    t.index ["exp"], name: "index_jwt_denylists_on_exp"
    t.index ["jti"], name: "index_jwt_denylists_on_jti", unique: true
  end

  create_table "login_histories", force: :cascade do |t|
    t.string "browser"
    t.datetime "created_at", null: false
    t.string "device_type"
    t.string "ip_address"
    t.string "os"
    t.datetime "sign_in_at"
    t.datetime "sign_out_at"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id", "sign_in_at"], name: "index_login_histories_on_user_id_and_sign_in_at"
    t.index ["user_id"], name: "index_login_histories_on_user_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "params"
    t.datetime "read_at"
    t.bigint "recipient_id", null: false
    t.string "recipient_type", null: false
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.index ["read_at"], name: "index_notifications_on_read_at"
    t.index ["recipient_type", "recipient_id"], name: "index_notifications_on_recipient"
  end

  create_table "patient_profiles", force: :cascade do |t|
    t.text "allergies"
    t.string "blood_type"
    t.text "chronic_diseases"
    t.datetime "created_at", null: false
    t.string "emergency_contact_name"
    t.string "emergency_contact_phone"
    t.string "insurance_number"
    t.string "insurance_provider"
    t.text "notes"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_patient_profiles_on_user_id"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.bigint "resource_id"
    t.string "resource_type"
    t.datetime "updated_at", null: false
    t.index ["name", "resource_type", "resource_id"], name: "index_roles_on_name_and_resource_type_and_resource_id"
    t.index ["resource_type", "resource_id"], name: "index_roles_on_resource"
  end

  create_table "rooms", force: :cascade do |t|
    t.bigint "clinic_id", null: false
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.bigint "department_id"
    t.string "name"
    t.string "room_number"
    t.integer "room_type"
    t.integer "status"
    t.datetime "updated_at", null: false
    t.index ["clinic_id", "room_number"], name: "index_rooms_on_clinic_id_and_room_number", unique: true
    t.index ["clinic_id"], name: "index_rooms_on_clinic_id"
    t.index ["department_id"], name: "index_rooms_on_department_id"
    t.index ["room_number"], name: "index_rooms_on_room_number"
    t.index ["status"], name: "index_rooms_on_status"
  end

  create_table "users", force: :cascade do |t|
    t.string "avatar"
    t.bigint "clinic_id"
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.datetime "deleted_at"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.integer "failed_attempts", default: 0, null: false
    t.string "first_name"
    t.integer "gender"
    t.string "last_name"
    t.datetime "last_sign_in_at"
    t.datetime "locked_at"
    t.datetime "oauth_expires_at"
    t.string "oauth_token"
    t.text "otp_backup_codes"
    t.string "otp_code"
    t.boolean "otp_enabled", default: false
    t.boolean "otp_pending_verification", default: false
    t.boolean "otp_required_for_login", default: false
    t.string "otp_secret"
    t.datetime "otp_sent_at"
    t.string "phone"
    t.string "provider"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "sign_in_count"
    t.integer "status"
    t.string "uid"
    t.string "unlock_token"
    t.datetime "updated_at", null: false
    t.index ["clinic_id", "status"], name: "index_users_on_clinic_id_and_status"
    t.index ["clinic_id"], name: "index_users_on_clinic_id"
    t.index ["deleted_at"], name: "index_users_on_deleted_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["phone"], name: "index_users_on_phone"
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["status"], name: "index_users_on_status"
    t.index ["unlock_token"], name: "index_users_on_unlock_token", unique: true
  end

  create_table "users_roles", id: false, force: :cascade do |t|
    t.bigint "role_id"
    t.bigint "user_id"
    t.index ["role_id"], name: "index_users_roles_on_role_id"
    t.index ["user_id", "role_id"], name: "index_users_roles_on_user_id_and_role_id"
    t.index ["user_id"], name: "index_users_roles_on_user_id"
  end

  add_foreign_key "audit_logs", "clinics"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "clinic_working_hours", "clinics"
  add_foreign_key "departments", "clinics"
  add_foreign_key "doctor_profiles", "clinics"
  add_foreign_key "doctor_profiles", "departments", on_delete: :nullify
  add_foreign_key "doctor_profiles", "users"
  add_foreign_key "login_histories", "users"
  add_foreign_key "patient_profiles", "users"
  add_foreign_key "rooms", "clinics"
  add_foreign_key "rooms", "departments", on_delete: :nullify
end
