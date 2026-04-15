
# 🏥 MediFlow - Healthcare Management Platform

> Nền tảng quản lý phòng khám & bệnh viện tư toàn diện
> **Stack:** Rails 8.1 API + Next.js 15 + PostgreSQL 16 + Redis 7

---

## 📑 Table of Contents

1. [Kiến Trúc Tổng Quan](#kiến-trúc-tổng-quan)
2. [Modules Nghiệp Vụ](#modules-nghiệp-vụ)
3. [Database Schema](#database-schema)
4. [Roadmap](#roadmap)
5. [Project Structure](#project-structure)
6. [API Documentation](#api-documentation)
7. [Setup &amp; Installation](#setup--installation)
8. [Testing](#testing)
9. [Conventions](#conventions)

---

## 🏗️ Kiến Trúc Tổng Quan


┌──────────────────────────────────────────────────────────────┐
│                   NEXT.JS 15 (FE) :3000                      │
│                                                              │
│   App Router + Server Components + shadcn/ui                 │
│   React Query (server state) + Zustand (client state)        │
│   NextAuth.js (session) + Axios (http client)                │
└─────────────────────────┬────────────────────────────────────┘
│ HTTPS REST + WebSocket (WS)
┌─────────────────────────▼────────────────────────────────────┐
│                 RAILS 8.1 API (BE) :3001                     │
│                                                              │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────────────────┐ │
│  │ Controllers │→ │  Services   │→ │  Models              │ │
│  │  (thin)     │  │ (biz logic) │  │  (DB + validations)  │ │
│  └─────────────┘  └─────────────┘  └──────────────────────┘ │
│                                                              │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────────────────┐ │
│  │   Pundit    │  │ Blueprinter │  │   ActionCable        │ │
│  │  (AuthZ)    │  │ (Serialize) │  │   (WebSocket)        │ │
│  └─────────────┘  └─────────────┘  └──────────────────────┘ │
│                                                              │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────────────────┐ │
│  │   Sidekiq   │  │   Noticed   │  │   ActionMailer       │ │
│  │   (Jobs)    │  │  (Notify)   │  │   (Email)            │ │
│  └─────────────┘  └─────────────┘  └──────────────────────┘ │
└─────────────────────────┬────────────────────────────────────┘
│
┌─────────────────────────▼────────────────────────────────────┐
│                    INFRASTRUCTURE                            │
│                                                              │
│  PostgreSQL :5432  │  Redis :6379  │  Sidekiq UI :9292      │
│  (Main Database)   │  (Cache+PubSub│  (Job Monitor)         │
└──────────────────────────────────────────────────────────────┘

### 🔄 Request Flow

Client Request
│
▼
Next.js 15
├── Server Component  →  Fetch trực tiếp Rails (SSR)
└── Client Component  →  React Query → Axios
│
JWT Authentication
│
Pundit Authorization
│
Controller (thin)
MAX 15 dòng/action
│
Service Layer
(business logic)
│
Model / ActiveRecord
│
Blueprinter Serializer
│
JSON Response

## 📦 Modules Nghiệp Vụ

🏥 MEDIFLOW - 15 MODULES
│
├── 1.  👤 AUTH & USER MANAGEMENT
│   ├── Đăng ký / Đăng nhập (Devise + JWT)
│   ├── OAuth Google (Omniauth)
│   ├── 2FA - OTP qua email/SMS
│   ├── Refresh Token / Blacklist Token (JwtDenylist)
│   ├── Quên / Reset / Đổi mật khẩu
│   ├── Account lockout (sai pass 5 lần)
│   ├── Login device history
│   └── Roles: SuperAdmin / Admin / Doctor
│            / Nurse / Receptionist / Patient
│
├── 2.  🏢 CLINIC MANAGEMENT (Multi-tenant)
│   ├── Tạo / Sửa / Xóa clinic (SuperAdmin)
│   ├── Mỗi clinic có staff riêng biệt
│   ├── Cài đặt giờ làm việc của clinic
│   ├── Holiday management (ngày lễ)
│   ├── Room management (Phòng 101, 102...)
│   ├── Service catalog (danh mục dịch vụ + giá)
│   └── CRUD Departments (Khoa/Phòng ban)
│
├── 3.  👨‍⚕️ DOCTOR MANAGEMENT
│   ├── Hồ sơ bác sĩ (chuyên khoa, bằng cấp)
│   ├── Certificate upload (bằng cấp, chứng chỉ)
│   ├── Lịch làm việc (shift management)
│   ├── Day-off request (xin nghỉ)
│   ├── Slot khám bệnh theo ngày
│   ├── Availability status (đang khám/rảnh)
│   ├── Đánh giá / Rating bác sĩ
│   └── Thống kê số lượng bệnh nhân đã khám
│
├── 4.  📅 APPOINTMENT SYSTEM
│   ├── Đặt lịch khám online
│   ├── Walk-in appointment (không đặt trước)
│   ├── Real-time slot availability
│   ├── Xác nhận / Từ chối (receptionist/doctor)
│   ├── Reminder email/SMS tự động (Sidekiq)
│   ├── Reschedule / Cancel appointment
│   ├── No-show handling
│   ├── Queue management (số thứ tự)
│   └── Waiting room real-time (ActionCable)
│
├── 5.  🏃 PATIENT MANAGEMENT
│   ├── Hồ sơ bệnh nhân (EMR)
│   ├── Patient code tự sinh (BN-2024-0001)
│   ├── Lịch sử khám bệnh
│   ├── Tiền sử bệnh / dị ứng thuốc
│   ├── Vital signs history (cân nặng, huyết áp)
│   ├── Guardian info (người giám hộ trẻ em)
│   ├── Kết quả xét nghiệm
│   └── Upload phim X-quang (ActiveStorage)
│
├── 6.  📋 MEDICAL RECORD
│   ├── Tạo bệnh án sau mỗi lần khám
│   ├── Chẩn đoán (ICD-10 codes)
│   ├── Vital signs ghi nhận khi khám
│   ├── Kê đơn thuốc
│   ├── Chỉ định xét nghiệm / chụp chiếu
│   ├── Ghi chú bác sĩ
│   ├── Follow-up date reminder
│   └── Export PDF bệnh án (Prawn)
│
├── 7.  💊 PHARMACY & INVENTORY
│   ├── Medicine categories
│   ├── Supplier management (nhà cung cấp)
│   ├── Quản lý kho thuốc
│   ├── Nhập / Xuất kho (batch/lot tracking)
│   ├── Liên kết đơn thuốc → trừ tồn kho tự động
│   ├── Drug interaction check (cảnh báo)
│   ├── Cảnh báo thuốc sắp hết (Sidekiq daily job)
│   └── Cảnh báo thuốc sắp hết hạn (Sidekiq)
│
├── 8.  💰 BILLING & PAYMENT
│   ├── Tạo hóa đơn tự động sau khám
│   ├── Bảng giá dịch vụ (service pricing)
│   ├── Discount / Promotion
│   ├── Tax / VAT calculation
│   ├── Thanh toán online (Stripe)
│   ├── Thanh toán tiền mặt
│   ├── Bảo hiểm y tế (insurance coverage)
│   ├── Refund management
│   ├── Công nợ bệnh nhân
│   ├── Financial reconciliation (đối soát)
│   └── Lịch sử thanh toán / Export hóa đơn PDF
│
├── 9.  🔬 LAB & DIAGNOSTICS
│   ├── Lab test catalog (danh mục xét nghiệm)
│   ├── Tạo phiếu chỉ định xét nghiệm
│   ├── Sample tracking (theo dõi mẫu)
│   ├── Upload kết quả xét nghiệm (file/images)
│   ├── Reference ranges (chỉ số bình thường)
│   ├── Critical value alerts (giá trị nguy hiểm)
│   ├── Thông báo kết quả cho bệnh nhân (Noticed)
│   └── Lịch sử kết quả theo từng bệnh nhân
│
├── 10. 💬 REAL-TIME FEATURES
│   ├── Chat bác sĩ - bệnh nhân (ActionCable)
│   ├── Read receipts (đã đọc chưa)
│   ├── Message attachments
│   ├── Live waiting room queue (ActionCable)
│   ├── Notifications real-time (ActionCable)
│   └── Online consultation status
│
├── 11. 📊 REPORTS & ANALYTICS
│   ├── Doanh thu theo ngày / tháng / năm
│   ├── So sánh kỳ này vs kỳ trước
│   ├── Thống kê lượt khám (theo bác sĩ / khoa)
│   ├── Bác sĩ khám nhiều nhất
│   ├── Bệnh phổ biến nhất (ICD-10 codes)
│   ├── Patient retention rate
│   ├── Export Excel (caxlsx)
│   ├── Export PDF báo cáo (Prawn)
│   └── Charts data (Groupdate)
│
├── 12. 🔔 NOTIFICATION SYSTEM
│   ├── In-app notifications (Noticed gem)
│   ├── Notification preferences (user tự chọn)
│   ├── Email notifications (ActionMailer + Mailgun)
│   ├── SMS notifications (Twilio)
│   └── Push notifications (FCM) - future
│
├── 13. 🔍 SEARCH & FILTER
│   ├── Global search (tìm tất cả trong 1 ô)
│   ├── Tìm bác sĩ theo chuyên khoa / tên
│   ├── Tìm bệnh nhân theo tên / SĐT / mã BN
│   ├── Full-text search bệnh án
│   └── pg_search (nâng cấp Elasticsearch sau)
│
├── 14. 👔 STAFF MANAGEMENT
│   ├── Ca làm việc (shift scheduling)
│   ├── Quản lý ngày nghỉ (leave management)
│   └── Chấm công (attendance)
│
└── 15. 🔒 AUDIT & COMPLIANCE
├── Data access logs (ai xem gì lúc nào)
├── Change history per record
└── Patient data export (GDPR-like)



## 👥 User Roles & Permissions

---

| Role | Quyền hạn |
|------|-----------|
| `super_admin` | Toàn quyền hệ thống, quản lý tất cả clinics |
| `admin` | Quản lý 1 clinic cụ thể, quản lý staff |
| `doctor` | Xem lịch khám, tạo bệnh án, kê đơn thuốc |
| `nurse` | Hỗ trợ bác sĩ, cập nhật vital signs, kho thuốc |
| `receptionist` | Đặt lịch, tiếp nhận bệnh nhân, thanh toán |
| `patient` | Đặt lịch, xem hồ sơ cá nhân, chat bác sĩ |
---
## 🗄️ Database Schema

### Tables Overview

── CORE ──────────────────────────────────────────────
users                  Tài khoản hệ thống
roles                  Rolify roles (6 roles)
users_roles            Rolify join table
jwt_denylists          Blacklisted JWT tokens

── CLINIC ────────────────────────────────────────────
clinics                Phòng khám / Chi nhánh
departments            Khoa / Phòng ban
rooms                  Phòng khám cụ thể (101, 102...)
clinic_working_hours   Giờ làm việc theo thứ
clinic_holidays        Ngày lễ / Ngày nghỉ
service_catalogs       Danh mục dịch vụ + giá

── PROFILES ──────────────────────────────────────────
doctor_profiles        Hồ sơ chuyên môn bác sĩ
doctor_schedules       Lịch làm việc bác sĩ
doctor_ratings         Đánh giá bác sĩ
patient_profiles       Hồ sơ bệnh nhân (EMR)
vital_signs            Chỉ số sinh tồn theo lần khám

── APPOINTMENT ───────────────────────────────────────
appointments           Lịch hẹn khám
appointment_slots      Slots thời gian khám

── MEDICAL ───────────────────────────────────────────
medical_records        Hồ sơ bệnh án
prescriptions          Đơn thuốc
lab_orders             Phiếu chỉ định xét nghiệm
lab_results            Kết quả xét nghiệm
lab_test_catalogs      Danh mục xét nghiệm

── PHARMACY ──────────────────────────────────────────
medicines              Kho thuốc
medicine_categories    Phân loại thuốc
suppliers              Nhà cung cấp
inventory_transactions Lịch sử nhập/xuất kho

── BILLING ───────────────────────────────────────────
bills                  Hóa đơn
bill_items             Chi tiết hóa đơn
payments               Giao dịch thanh toán
refunds                Hoàn tiền

── COMMUNICATION ─────────────────────────────────────
notifications          Thông báo hệ thống (Noticed)
messages               Chat realtime
notification_preferences Cài đặt thông báo của user

── STAFF ─────────────────────────────────────────────
shifts                 Ca làm việc
leave_requests         Đơn xin nghỉ
attendances            Chấm công

── SYSTEM ────────────────────────────────────────────
audit_logs             Lịch sử thay đổi / truy cập

### Key Relations


Clinic
├── has_many :departments
├── has_many :rooms
├── has_many :clinic_working_hours
├── has_many :clinic_holidays
├── has_many :service_catalogs
└── has_many :users (staff)

User
├── belongs_to :clinic (optional)
├── has_one :doctor_profile
├── has_one :patient_profile
└── has_many :notifications

DoctorProfile
├── belongs_to :user
├── belongs_to :clinic
├── belongs_to :department
├── has_many :doctor_schedules
├── has_many :doctor_ratings
└── has_many :appointments

PatientProfile
├── belongs_to :user
├── has_many :appointments
├── has_many :vital_signs
└── has_many :medical_records (via appointments)

Appointment
├── belongs_to :patient (User)
├── belongs_to :doctor_profile
├── belongs_to :clinic
├── belongs_to :room (optional)
├── has_one :medical_record
└── has_one :bill

MedicalRecord
├── belongs_to :appointment
├── has_many :prescriptions
├── has_many :lab_orders
├── has_one :vital_sign
└── has_many_attached :files

Bill
├── belongs_to :appointment
├── has_many :bill_items
└── has_one :payment


### Index Strategy

```sql
-- Users
INDEX users(email)              -- login lookup
INDEX users(clinic_id, status)  -- staff by clinic
INDEX users(deleted_at)         -- soft delete

-- Appointments (most queried)
INDEX appointments(doctor_profile_id, scheduled_date)
INDEX appointments(patient_id, status)
INDEX appointments(clinic_id, scheduled_date)
INDEX appointments(status, scheduled_date)

-- Medical Records
INDEX medical_records(patient_id)
INDEX medical_records(appointment_id)

-- Bills
INDEX bills(appointment_id)
INDEX bills(status)

-- Audit
INDEX audit_logs(resource_type, resource_id)
INDEX audit_logs(user_id)
INDEX audit_logs(created_at)
```


## Module → Phase Mapping

Phase 1 (Foundation)
├── Module 1  - Auth & User Management
├── Module 2  - Clinic Management
├── Module 3  - Doctor Management (profiles cơ bản)
└── Module 15 - Audit (cơ bản)

Phase 2 (Appointment)
├── Module 3  - Doctor (Schedule + Slots + Rating)
└── Module 4  - Appointment System

Phase 3 (Medical)
├── Module 5  - Patient Management
└── Module 6  - Medical Record

Phase 4 (Pharmacy + Billing)
├── Module 7  - Pharmacy & Inventory
└── Module 8  - Billing & Payment

Phase 5 (Advanced)
├── Module 9  - Lab & Diagnostics
├── Module 10 - Real-time Features
└── Module 12 - Notification System

Phase 6 (Reports + Complete)
├── Module 11 - Reports & Analytics
├── Module 13 - Search & Filter
├── Module 14 - Staff Management
└── Module 15 - Audit & Compliance (hoàn thiện)


## 🛣️ Roadmap Chi Tiết

### ✅ Phase 1 - Foundation (Tuần 1-2)

Backend:
  ✅ Rails 8.1 API project setup
  ✅ PostgreSQL schema cơ bản
  ✅ Devise + JWT + JwtDenylist
  ✅ Rolify (6 roles) + Pundit policies
  ✅ Service Layer pattern (ApplicationService)
  ✅ Blueprinter serializers
  ✅ Pagy pagination
  ✅ Rack::Attack rate limiting
  ✅ Lograge structured logging
  ✅ Soft delete pattern
  ✅ Current attributes (thread-safe)
  ✅ Audit logs (cơ bản)
  ✅ Noticed notifications table
  ✅ RSpec + FactoryBot setup
  ✅ Seeds (test accounts)
  ✅ CORS configuration

  Module 1 - Auth:
  ✅ Đăng ký / Đăng nhập
  ✅ JWT + JwtDenylist (blacklist)
  ✅ Quên / Reset / Đổi mật khẩu
  ✅ 6 Roles
  🔲 OAuth Google
  🔲 2FA OTP
  🔲 Refresh Token
  🔲 Account lockout
  🔲 Login device history

  Module 2 - Clinic:
  ✅ CRUD Clinic
  ✅ CRUD Departments
  🔲 Room management
  🔲 Clinic working hours
  🔲 Holiday management
  🔲 Service catalog

  Module 3 - Doctor:
  ✅ DoctorProfile model
  🔲 DoctorProfile API
  🔲 DoctorSchedule model + API
  🔲 Rating model
  🔲 PatientProfile API

Frontend:
  ✅ Next.js 15 + TypeScript
  ✅ NextAuth.js + JWT
  ✅ Axios + interceptors
  ✅ React Query
  ✅ Zustand store
  ✅ Protected routes (middleware)
  ✅ Login / Register UI
  ✅ Dashboard layout
  ✅ Role-based sidebar

### Phase 2 - Appointment System (Tuần 3-4)

Module 3 - Doctor (hoàn thiện):
  🔲 DoctorProfile CRUD API
  🔲 Doctor schedule (ca làm việc)
  🔲 Doctor slots generation
  🔲 Day-off request
  🔲 Availability status
  🔲 Rating & Review API
  🔲 Doctor statistics

Module 4 - Appointment:
  🔲 Appointment CRUD
  🔲 Walk-in appointment
  🔲 Real-time slot availability (ActionCable)
  🔲 Confirm / Reject flow
  🔲 Reschedule / Cancel
  🔲 No-show handling
  🔲 Queue management
  🔲 Waiting room (ActionCable)
  🔲 Email reminder (Sidekiq)
  🔲 AppointmentPolicy (Pundit)
  🔲 Appointment notifications (Noticed)

### Phase 3 - Medical Records (Tuần 5-6)

Module 5 - Patient:
  🔲 PatientProfile CRUD API
  🔲 Patient code tự sinh (BN-YYYY-XXXX)
  🔲 Vital signs CRUD
  🔲 Guardian info
  🔲 Medical history view

Module 6 - Medical Record:
  🔲 Medical record CRUD
  🔲 ICD-10 code integration
  🔲 Vital signs trong bệnh án
  🔲 Prescription management
  🔲 Lab order creation
  🔲 File upload (ActiveStorage + S3)
  🔲 Follow-up reminder (Sidekiq)
  🔲 PDF export (Prawn)
  🔲 MedicalRecordPolicy

### Phase 4 - Pharmacy & Billing (Tuần 7-8)

Module 7 - Pharmacy:
  🔲 Medicine categories
  🔲 Supplier management
  🔲 Medicine CRUD
  🔲 Inventory transactions
  🔲 Batch/lot tracking
  🔲 Drug interaction check
  🔲 Low stock alert (Sidekiq)
  🔲 Expiry alert (Sidekiq)
  🔲 Auto deduct khi kê đơn

Module 8 - Billing:
  🔲 Service catalog + pricing
  🔲 Auto bill generation
  🔲 Bill items management
  🔲 Discount / Promotion
  🔲 VAT calculation
  🔲 Insurance coverage
  🔲 Stripe payment
  🔲 Cash payment
  🔲 Refund management
  🔲 Debt tracking
  🔲 Daily reconciliation
  🔲 Receipt PDF (Prawn)

### Phase 5 - Advanced Features (Tuần 9-10)

Module 9 - Lab & Diagnostics:
  🔲 Lab test catalog
  🔲 Lab order CRUD
  🔲 Sample tracking
  🔲 Result upload
  🔲 Reference ranges
  🔲 Critical value alerts
  🔲 Patient notification

Module 10 - Real-time:
  🔲 Chat (ActionCable)
  🔲 Read receipts
  🔲 Message attachments
  🔲 Live waiting room
  🔲 Online status

Module 12 - Notifications:
  🔲 Notification preferences
  🔲 Email (ActionMailer + Mailgun)
  🔲 SMS (Twilio)
  🔲 In-app (Noticed)

### Phase 6 - Reports & Complete (Tuần 11-12)

Module 11 - Reports:
  🔲 Revenue reports (Groupdate)
  🔲 Period comparison
  🔲 Doctor performance
  🔲 Disease statistics
  🔲 Patient retention
  🔲 Excel export (caxlsx)
  🔲 PDF reports (Prawn)

Module 13 - Search:
  🔲 Global search
  🔲 Doctor search
  🔲 Patient search
  🔲 Medical record search
  🔲 pg_search full-text

Module 14 - Staff Management:
  🔲 Shift scheduling
  🔲 Leave management
  🔲 Attendance tracking

Module 15 - Audit & Compliance:
  🔲 Data access logs
  🔲 Change history
  🔲 Patient data export

Deploy:
  🔲 Docker setup
  🔲 Kamal deploy config
  🔲 Full RSpec coverage (>80%)

## Project Structure

mediflow/
├── mediflow-api/                    # Rails 8.1 Backend
│   ├── app/
│   │   ├── channels/                # ActionCable
│   │   │   ├── application_cable/
│   │   │   ├── chat_channel.rb
│   │   │   ├── notification_channel.rb
│   │   │   └── waiting_room_channel.rb
│   │   │
│   │   ├── controllers/
│   │   │   └── api/v1/
│   │   │       ├── auth/
│   │   │       │   ├── sessions_controller.rb
│   │   │       │   ├── registrations_controller.rb
│   │   │       │   └── passwords_controller.rb
│   │   │       ├── base_controller.rb
│   │   │       ├── profile_controller.rb
│   │   │       ├── clinics_controller.rb
│   │   │       ├── departments_controller.rb
│   │   │       ├── rooms_controller.rb
│   │   │       ├── users_controller.rb
│   │   │       ├── doctor_profiles_controller.rb
│   │   │       ├── doctor_schedules_controller.rb
│   │   │       ├── patient_profiles_controller.rb
│   │   │       ├── appointments_controller.rb
│   │   │       ├── medical_records_controller.rb
│   │   │       ├── prescriptions_controller.rb
│   │   │       ├── lab_orders_controller.rb
│   │   │       ├── medicines_controller.rb
│   │   │       ├── bills_controller.rb
│   │   │       ├── payments_controller.rb
│   │   │       ├── notifications_controller.rb
│   │   │       ├── messages_controller.rb
│   │   │       └── reports_controller.rb
│   │   │
│   │   ├── jobs/                    # Sidekiq
│   │   │   ├── appointment_reminder_job.rb
│   │   │   ├── follow_up_reminder_job.rb
│   │   │   ├── medicine_expiry_alert_job.rb
│   │   │   ├── low_stock_alert_job.rb
│   │   │   └── generate_report_job.rb
│   │   │
│   │   ├── mailers/
│   │   │   ├── appointment_mailer.rb
│   │   │   └── patient_mailer.rb
│   │   │
│   │   ├── models/
│   │   │   ├── concerns/
│   │   │   │   ├── auditable.rb
│   │   │   │   ├── searchable.rb
│   │   │   │   └── statusable.rb
│   │   │   ├── current.rb
│   │   │   ├── application_record.rb
│   │   │   ├── user.rb
│   │   │   ├── jwt_denylist.rb
│   │   │   ├── clinic.rb
│   │   │   ├── department.rb
│   │   │   ├── room.rb
│   │   │   ├── clinic_working_hour.rb
│   │   │   ├── clinic_holiday.rb
│   │   │   ├── service_catalog.rb
│   │   │   ├── doctor_profile.rb
│   │   │   ├── doctor_schedule.rb
│   │   │   ├── doctor_rating.rb
│   │   │   ├── patient_profile.rb
│   │   │   ├── vital_sign.rb
│   │   │   ├── appointment.rb
│   │   │   ├── medical_record.rb
│   │   │   ├── prescription.rb
│   │   │   ├── lab_order.rb
│   │   │   ├── lab_result.rb
│   │   │   ├── lab_test_catalog.rb
│   │   │   ├── medicine.rb
│   │   │   ├── medicine_category.rb
│   │   │   ├── supplier.rb
│   │   │   ├── inventory_transaction.rb
│   │   │   ├── bill.rb
│   │   │   ├── bill_item.rb
│   │   │   ├── payment.rb
│   │   │   ├── refund.rb
│   │   │   ├── notification.rb
│   │   │   ├── message.rb
│   │   │   ├── notification_preference.rb
│   │   │   ├── shift.rb
│   │   │   ├── leave_request.rb
│   │   │   ├── attendance.rb
│   │   │   └── audit_log.rb
│   │   │
│   │   ├── notifications/           # Noticed
│   │   │   ├── appointment_confirmed_notification.rb
│   │   │   ├── appointment_reminder_notification.rb
│   │   │   ├── lab_result_ready_notification.rb
│   │   │   └── low_stock_notification.rb
│   │   │
│   │   ├── policies/                # Pundit
│   │   │   ├── application_policy.rb
│   │   │   ├── clinic_policy.rb
│   │   │   ├── user_policy.rb
│   │   │   ├── department_policy.rb
│   │   │   ├── doctor_profile_policy.rb
│   │   │   ├── patient_profile_policy.rb
│   │   │   ├── appointment_policy.rb
│   │   │   ├── medical_record_policy.rb
│   │   │   ├── medicine_policy.rb
│   │   │   └── bill_policy.rb
│   │   │
│   │   ├── serializers/             # Blueprinter
│   │   │   ├── base_serializer.rb
│   │   │   ├── user_serializer.rb
│   │   │   ├── clinic_serializer.rb
│   │   │   ├── department_serializer.rb
│   │   │   ├── doctor_profile_serializer.rb
│   │   │   ├── patient_profile_serializer.rb
│   │   │   ├── appointment_serializer.rb
│   │   │   ├── medical_record_serializer.rb
│   │   │   ├── bill_serializer.rb
│   │   │   └── notification_serializer.rb
│   │   │
│   │   └── services/                # Business Logic
│   │       ├── application_service.rb
│   │       ├── clinics/
│   │       ├── users/
│   │       ├── departments/
│   │       ├── doctors/
│   │       ├── appointments/
│   │       ├── medical_records/
│   │       ├── pharmacy/
│   │       ├── billing/
│   │       ├── lab/
│   │       └── notifications/
│   │
│   ├── config/
│   │   ├── initializers/
│   │   │   ├── cors.rb
│   │   │   ├── devise.rb
│   │   │   ├── pagy.rb
│   │   │   ├── redis.rb
│   │   │   ├── sidekiq.rb
│   │   │   ├── rack_attack.rb
│   │   │   └── lograge.rb
│   │   ├── routes.rb
│   │   ├── database.yml
│   │   └── sidekiq.yml
│   │
│   ├── db/
│   │   ├── migrate/
│   │   └── seeds.rb
│   │
│   └── spec/
│       ├── factories/
│       ├── models/
│       ├── requests/
│       ├── services/
│       └── support/
│
└── mediflow-fe/                     # Next.js 15 Frontend
    ├── src/
    │   ├── app/
    │   │   ├── (auth)/
    │   │   │   ├── login/
    │   │   │   └── register/
    │   │   ├── (dashboard)/
    │   │   │   ├── dashboard/
    │   │   │   ├── appointments/
    │   │   │   ├── patients/
    │   │   │   ├── doctors/
    │   │   │   ├── medical-records/
    │   │   │   ├── pharmacy/
    │   │   │   ├── billing/
    │   │   │   ├── lab/
    │   │   │   ├── reports/
    │   │   │   ├── staff/
    │   │   │   ├── clinics/
    │   │   │   ├── users/
    │   │   │   └── settings/
    │   │   └── api/auth/
    │   │
    │   ├── components/
    │   │   ├── ui/               # shadcn/ui
    │   │   ├── layout/
    │   │   │   ├── Sidebar.tsx
    │   │   │   └── Header.tsx
    │   │   ├── auth/
    │   │   ├── appointments/
    │   │   ├── patients/
    │   │   ├── doctors/
    │   │   └── shared/
    │   │
    │   ├── lib/
    │   │   ├── api.ts
    │   │   ├── auth.ts
    │   │   └── utils.ts
    │   │
    │   ├── hooks/
    │   │   ├── useAuth.ts
    │   │   ├── useClinics.ts
    │   │   ├── useAppointments.ts
    │   │   └── useWebSocket.ts
    │   │
    │   ├── services/
    │   │   ├── authService.ts
    │   │   ├── clinicService.ts
    │   │   ├── appointmentService.ts
    │   │   └── patientService.ts
    │   │
    │   ├── store/
    │   │   └── authStore.ts
    │   │
    │   └── types/
    │       ├── index.ts
    │       ├── api.ts
    │       ├── auth.ts
    │       └── clinic.ts
    │
    └── public/


## API Documentation

### Auth Endpoints

POST   /api/v1/auth/sign_up           Đăng ký
POST   /api/v1/auth/sign_in           Đăng nhập → JWT
DELETE /api/v1/auth/sign_out          Đăng xuất
POST   /api/v1/auth/password          Quên mật khẩu
PUT    /api/v1/auth/password          Reset mật khẩu
GET    /api/v1/profile/me             Thông tin user hiện tại
PATCH  /api/v1/profile/update         Cập nhật profile
PATCH  /api/v1/profile/change_password Đổi mật khẩu


### Clinic Endpoints

GET    /api/v1/clinics                Danh sách clinics
POST   /api/v1/clinics                Tạo clinic (super_admin)
GET    /api/v1/clinics/:id            Chi tiết clinic
PATCH  /api/v1/clinics/:id            Cập nhật clinic
DELETE /api/v1/clinics/:id            Xóa clinic (soft)
GET    /api/v1/clinics/:id/departments       Danh sách khoa
POST   /api/v1/clinics/:id/departments       Tạo khoa
PATCH  /api/v1/clinics/:id/departments/:id   Cập nhật khoa
DELETE /api/v1/clinics/:id/departments/:id   Xóa khoa


### User Endpoints

GET    /api/v1/users                  Danh sách users (admin)
GET    /api/v1/users/:id              Chi tiết user
PATCH  /api/v1/users/:id              Cập nhật user
DELETE /api/v1/users/:id              Xóa user (soft)
POST   /api/v1/users/:id/assign_role  Gán role
DELETE /api/v1/users/:id/remove_role  Xóa role

### API Response Format


// ✅ Success
{
  "success": true,
  "message": "Success",
  "data": {},
  "meta": {
    "current_page": 1,
    "total_pages": 5,
    "total_count": 100,
    "per_page": 20
  }
}

// ❌ Error
{
  "success": false,
  "message": "Validation failed",
  "errors": ["Email is invalid"],
  "code": "VALIDATION_ERROR"
}


### Error Codes

VALIDATION_ERROR     422  Dữ liệu không hợp lệ
NOT_FOUND            404  Resource không tồn tại
FORBIDDEN            403  Không có quyền truy cập
INVALID_CREDENTIALS  401  Sai email / password
INVALID_TOKEN        401  JWT không hợp lệ / hết hạn
RATE_LIMITED         429  Quá nhiều request
BAD_REQUEST          400  Request không hợp lệ


## Setup & Installation

### Prerequisites

ruby  3.2.2
rails 8.1.3
node  22.x
postgresql 16
redis 7


### Backend

cd mediflow-api
cp .env.example .env

# Cập nhật .env với credentials

bundle install
rails db:create db:migrate db:seed
rails server -p 3001

# Terminal 2 - Background jobs

bundle exec sidekiq


### Frontend

cd mediflow-fe
cp .env.example .env.local

# Cập nhật .env.local

npm install
npm run dev


### Test Accounts (sau khi seed)

SuperAdmin : superadmin@mediflow.com / Admin@123456
Admin      : admin@mediflow.com      / Admin@123456
Doctor     : doctor@mediflow.com     / Admin@123456
Patient    : patient@mediflow.com    / Admin@123456


## 🧪 Testing

cd mediflow-api

# Chạy tất cả tests

bundle exec rspec

# Format đẹp

bundle exec rspec --format documentation --color

# 1 file cụ thể

bundle exec rspec spec/models/user_spec.rb

# Coverage report

open coverage/index.html

## 📝 Conventions

### Git Commit Format

feat:     Thêm tính năng mới
fix:      Sửa bug
test:     Thêm / sửa tests
refactor: Refactor không đổi behavior
docs:     Cập nhật documentation
chore:    Config, dependencies


### Service Layer Rules

1. Mỗi service = 1 business action
2. Trả về Result.new(success?, data, errors)
3. Không raise exceptions → return failure()
4. Log tất cả important actions
5. Wrap multi-step DB trong transaction
6. Controller chỉ: parse → call service → render
7. Controller MAX 15 dòng/action

### Code Style

- Frozen string literal mọi file Ruby
- Explicit return trong service failures
- Log format: [ClassName] action detail
- Scope: not_deleted, active, ordered
- Enum prefix: true (status_active, not active)
