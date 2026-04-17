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

ActiveRecord::Schema[8.1].define(version: 2026_04_22_104209) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "appointment_slots", force: :cascade do |t|
    t.integer "booked_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.bigint "doctor_profile_id", null: false
    t.time "end_time", null: false
    t.datetime "held_until"
    t.integer "max_capacity", default: 1, null: false
    t.bigint "room_id"
    t.date "slot_date", null: false
    t.time "start_time", null: false
    t.string "status", default: "available", null: false
    t.datetime "updated_at", null: false
    t.index ["doctor_profile_id", "slot_date", "start_time"], name: "idx_slots_unique_doctor_datetime", unique: true
    t.index ["doctor_profile_id", "slot_date"], name: "index_appointment_slots_on_doctor_profile_id_and_slot_date"
    t.index ["doctor_profile_id"], name: "index_appointment_slots_on_doctor_profile_id"
    t.index ["room_id"], name: "index_appointment_slots_on_room_id"
    t.index ["slot_date", "status"], name: "index_appointment_slots_on_slot_date_and_status"
  end

  create_table "appointments", force: :cascade do |t|
    t.bigint "appointment_slot_id"
    t.string "appointment_type", default: "scheduled", null: false
    t.text "cancel_reason"
    t.datetime "checked_in_at"
    t.bigint "clinic_id", null: false
    t.datetime "created_at", null: false
    t.bigint "doctor_profile_id", null: false
    t.boolean "is_flagged", default: false, null: false
    t.text "notes"
    t.bigint "patient_id", null: false
    t.integer "queue_number"
    t.bigint "room_id"
    t.date "scheduled_date", null: false
    t.time "scheduled_time", null: false
    t.bigint "service_catalog_id"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["appointment_slot_id"], name: "index_appointments_on_appointment_slot_id"
    t.index ["clinic_id", "scheduled_date"], name: "index_appointments_on_clinic_id_and_scheduled_date"
    t.index ["clinic_id"], name: "index_appointments_on_clinic_id"
    t.index ["doctor_profile_id", "scheduled_date"], name: "index_appointments_on_doctor_profile_id_and_scheduled_date"
    t.index ["doctor_profile_id"], name: "index_appointments_on_doctor_profile_id"
    t.index ["patient_id", "status"], name: "index_appointments_on_patient_id_and_status"
    t.index ["patient_id"], name: "index_appointments_on_patient_id"
    t.index ["room_id"], name: "index_appointments_on_room_id"
    t.index ["service_catalog_id"], name: "index_appointments_on_service_catalog_id"
    t.index ["status", "scheduled_date"], name: "index_appointments_on_status_and_scheduled_date"
  end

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

  create_table "clinic_holidays", force: :cascade do |t|
    t.bigint "clinic_id", null: false
    t.datetime "created_at", null: false
    t.date "date", null: false
    t.datetime "deleted_at"
    t.string "holiday_type", default: "one_time", null: false
    t.string "name", null: false
    t.text "notes"
    t.boolean "recurring", default: false, null: false
    t.datetime "updated_at", null: false
    t.index ["clinic_id", "date"], name: "index_clinic_holidays_on_clinic_id_and_date"
    t.index ["clinic_id"], name: "index_clinic_holidays_on_clinic_id"
    t.index ["deleted_at"], name: "index_clinic_holidays_on_deleted_at"
  end

  create_table "clinic_working_hours", force: :cascade do |t|
    t.bigint "clinic_id", null: false
    t.time "close_time"
    t.datetime "created_at", null: false
    t.integer "day_of_week"
    t.datetime "deleted_at"
    t.boolean "is_closed"
    t.boolean "is_open", default: true, null: false
    t.integer "max_per_slot", default: 1, null: false
    t.time "open_time"
    t.integer "slot_duration", default: 30, null: false
    t.datetime "updated_at", null: false
    t.index ["clinic_id", "day_of_week"], name: "index_clinic_working_hours_on_clinic_id_and_day_of_week", unique: true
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
    t.decimal "average_rating_cached", precision: 3, scale: 2, default: "0.0", null: false
    t.text "bio"
    t.bigint "clinic_id", null: false
    t.decimal "consultation_fee"
    t.datetime "created_at", null: false
    t.bigint "department_id"
    t.text "education"
    t.string "license_number"
    t.string "specialization"
    t.integer "status"
    t.integer "total_ratings_cached", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.integer "years_of_experience"
    t.index ["average_rating_cached"], name: "index_doctor_profiles_on_average_rating_cached"
    t.index ["clinic_id"], name: "index_doctor_profiles_on_clinic_id"
    t.index ["department_id"], name: "index_doctor_profiles_on_department_id"
    t.index ["license_number"], name: "index_doctor_profiles_on_license_number", unique: true
    t.index ["specialization"], name: "index_doctor_profiles_on_specialization"
    t.index ["status"], name: "index_doctor_profiles_on_status"
    t.index ["total_ratings_cached"], name: "index_doctor_profiles_on_total_ratings_cached"
    t.index ["user_id"], name: "index_doctor_profiles_on_user_id"
  end

  create_table "doctor_ratings", force: :cascade do |t|
    t.bigint "appointment_id", null: false
    t.text "comment"
    t.datetime "created_at", null: false
    t.bigint "doctor_profile_id", null: false
    t.bigint "patient_id", null: false
    t.integer "rating", null: false
    t.string "status", default: "published", null: false
    t.datetime "updated_at", null: false
    t.index ["appointment_id"], name: "index_doctor_ratings_on_appointment_id", unique: true
    t.index ["doctor_profile_id", "patient_id"], name: "index_doctor_ratings_on_doctor_profile_id_and_patient_id"
    t.index ["doctor_profile_id"], name: "index_doctor_ratings_on_doctor_profile_id"
    t.index ["patient_id"], name: "index_doctor_ratings_on_patient_id"
    t.index ["rating"], name: "index_doctor_ratings_on_rating"
  end

  create_table "doctor_schedules", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "day_of_week", null: false
    t.bigint "doctor_profile_id", null: false
    t.date "effective_from", null: false
    t.date "effective_to"
    t.time "end_time", null: false
    t.boolean "is_active", default: true, null: false
    t.integer "max_patients", default: 20, null: false
    t.bigint "room_id"
    t.time "start_time", null: false
    t.datetime "updated_at", null: false
    t.index ["doctor_profile_id", "day_of_week"], name: "index_doctor_schedules_on_doctor_profile_id_and_day_of_week"
    t.index ["doctor_profile_id", "is_active"], name: "index_doctor_schedules_on_doctor_profile_id_and_is_active"
    t.index ["doctor_profile_id"], name: "index_doctor_schedules_on_doctor_profile_id"
    t.index ["room_id"], name: "index_doctor_schedules_on_room_id"
  end

  create_table "jwt_denylists", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "exp", null: false
    t.string "jti", null: false
    t.datetime "updated_at", null: false
    t.index ["exp"], name: "index_jwt_denylists_on_exp"
    t.index ["jti"], name: "index_jwt_denylists_on_jti", unique: true
  end

  create_table "leave_requests", force: :cascade do |t|
    t.text "admin_note"
    t.datetime "approved_at"
    t.bigint "approved_by_id"
    t.datetime "created_at", null: false
    t.bigint "doctor_profile_id", null: false
    t.date "end_date", null: false
    t.text "reason", null: false
    t.date "start_date", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["approved_by_id"], name: "index_leave_requests_on_approved_by_id"
    t.index ["doctor_profile_id", "status"], name: "index_leave_requests_on_doctor_profile_id_and_status"
    t.index ["doctor_profile_id"], name: "index_leave_requests_on_doctor_profile_id"
    t.index ["start_date", "end_date"], name: "index_leave_requests_on_start_date_and_end_date"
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
    t.text "notes"
    t.string "room_number"
    t.integer "room_type"
    t.integer "status"
    t.datetime "updated_at", null: false
    t.index ["clinic_id", "room_number"], name: "index_rooms_on_clinic_id_and_room_number", unique: true
    t.index ["clinic_id", "room_type"], name: "index_rooms_on_clinic_id_and_room_type"
    t.index ["clinic_id", "status"], name: "index_rooms_on_clinic_id_and_status"
    t.index ["clinic_id"], name: "index_rooms_on_clinic_id"
    t.index ["deleted_at"], name: "index_rooms_on_deleted_at"
    t.index ["department_id"], name: "index_rooms_on_department_id"
    t.index ["room_number"], name: "index_rooms_on_room_number"
    t.index ["status"], name: "index_rooms_on_status"
  end

  create_table "search_logs", force: :cascade do |t|
    t.bigint "clinic_id"
    t.datetime "created_at", null: false
    t.jsonb "matched_keywords", default: [], null: false
    t.string "normalized_query"
    t.string "query"
    t.integer "result_count", default: 0, null: false
    t.string "suggested_specialty"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["clinic_id"], name: "index_search_logs_on_clinic_id"
    t.index ["created_at"], name: "index_search_logs_on_created_at"
    t.index ["matched_keywords"], name: "index_search_logs_on_matched_keywords", using: :gin
    t.index ["normalized_query"], name: "index_search_logs_on_normalized_query"
    t.index ["suggested_specialty"], name: "index_search_logs_on_suggested_specialty"
    t.index ["user_id"], name: "index_search_logs_on_user_id"
  end

  create_table "search_query_stats", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "normalized_query", null: false
    t.integer "search_count", default: 0, null: false
    t.date "stat_date", null: false
    t.string "suggested_specialty"
    t.datetime "updated_at", null: false
    t.integer "zero_result_count", default: 0, null: false
    t.index ["normalized_query"], name: "index_search_query_stats_on_normalized_query"
    t.index ["stat_date", "normalized_query", "suggested_specialty"], name: "idx_search_query_stats_unique_daily_query_specialty", unique: true
    t.index ["stat_date"], name: "index_search_query_stats_on_stat_date"
    t.index ["suggested_specialty"], name: "index_search_query_stats_on_suggested_specialty"
  end

  create_table "service_catalogs", force: :cascade do |t|
    t.decimal "base_price", precision: 10, scale: 2, null: false
    t.bigint "clinic_id", null: false
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.bigint "department_id"
    t.text "description"
    t.integer "duration", default: 30, null: false
    t.string "name", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["clinic_id", "status"], name: "index_service_catalogs_on_clinic_id_and_status"
    t.index ["clinic_id"], name: "index_service_catalogs_on_clinic_id"
    t.index ["deleted_at"], name: "index_service_catalogs_on_deleted_at"
    t.index ["department_id", "status"], name: "index_service_catalogs_on_department_id_and_status"
    t.index ["department_id"], name: "index_service_catalogs_on_department_id"
  end

  create_table "symptom_synonyms", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "keyword", null: false
    t.string "normalized_keyword", null: false
    t.string "specialty", null: false
    t.datetime "updated_at", null: false
    t.integer "weight", default: 10, null: false
    t.index ["active"], name: "index_symptom_synonyms_on_active"
    t.index ["normalized_keyword", "specialty"], name: "idx_symptom_synonyms_unique_keyword_specialty", unique: true
    t.index ["normalized_keyword"], name: "index_symptom_synonyms_on_normalized_keyword"
    t.index ["specialty"], name: "index_symptom_synonyms_on_specialty"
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
    t.datetime "invitation_accepted_at"
    t.datetime "invitation_sent_at"
    t.string "invitation_token"
    t.bigint "invited_by_id"
    t.boolean "is_flagged", default: false, null: false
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
    t.index ["invitation_token"], name: "index_users_on_invitation_token", unique: true
    t.index ["invited_by_id"], name: "index_users_on_invited_by_id"
    t.index ["is_flagged"], name: "index_users_on_is_flagged"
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

  add_foreign_key "appointment_slots", "doctor_profiles"
  add_foreign_key "appointment_slots", "rooms"
  add_foreign_key "appointments", "appointment_slots"
  add_foreign_key "appointments", "clinics"
  add_foreign_key "appointments", "doctor_profiles"
  add_foreign_key "appointments", "rooms"
  add_foreign_key "appointments", "service_catalogs"
  add_foreign_key "appointments", "users", column: "patient_id"
  add_foreign_key "audit_logs", "clinics"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "clinic_holidays", "clinics"
  add_foreign_key "clinic_working_hours", "clinics"
  add_foreign_key "departments", "clinics"
  add_foreign_key "doctor_profiles", "clinics"
  add_foreign_key "doctor_profiles", "departments", on_delete: :nullify
  add_foreign_key "doctor_profiles", "users"
  add_foreign_key "doctor_ratings", "appointments"
  add_foreign_key "doctor_ratings", "doctor_profiles"
  add_foreign_key "doctor_ratings", "users", column: "patient_id"
  add_foreign_key "doctor_schedules", "doctor_profiles"
  add_foreign_key "doctor_schedules", "rooms"
  add_foreign_key "leave_requests", "doctor_profiles"
  add_foreign_key "leave_requests", "users", column: "approved_by_id"
  add_foreign_key "login_histories", "users"
  add_foreign_key "patient_profiles", "users"
  add_foreign_key "rooms", "clinics"
  add_foreign_key "rooms", "departments", on_delete: :nullify
  add_foreign_key "search_logs", "clinics"
  add_foreign_key "search_logs", "users"
  add_foreign_key "service_catalogs", "clinics"
  add_foreign_key "service_catalogs", "departments"
end
