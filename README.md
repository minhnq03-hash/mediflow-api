## 🎯 Giới thiệu

MediFlow là nền tảng quản lý phòng khám & bệnh viện tư toàn diện,
được xây dựng để giải quyết các vấn đề:

**Dành cho ai:**
- 🏥 Phòng khám tư nhân / Bệnh viện tư
- 👨‍⚕️ Bác sĩ muốn quản lý lịch khám online
- 🧑‍💼 Admin clinic quản lý toàn bộ vận hành
- 👤 Bệnh nhân đặt lịch, xem hồ sơ bệnh án

**Giải quyết vấn đề gì:**
- ❌ Đặt lịch thủ công qua điện thoại → ✅ Online booking 24/7
- ❌ Hồ sơ bệnh án giấy tờ → ✅ EMR điện tử
- ❌ Quản lý kho thuốc excel → ✅ Pharmacy management
- ❌ Thanh toán tiền mặt → ✅ Stripe + cash
- ❌ Không có báo cáo → ✅ Analytics dashboard

**Quy mô:**
- Multi-tenant: nhiều clinic trên cùng 1 hệ thống
- 6 roles: SuperAdmin/Admin/Doctor/Nurse/Receptionist/Patient
- Real-time: ActionCable WebSocket
- Background jobs: Sidekiq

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

### Tech Stack:
| Layer | Technology | Purpose |
|-------|-----------|---------|
| Frontend | Next.js 15 + TypeScript | App Router, SSR/CSR |
| UI | shadcn/ui + TailwindCSS | Component library |
| State | React Query + Zustand | Server/client state |
| Auth FE | NextAuth.js | Session management |
| Backend | Rails 8.1 API | REST API |
| Auth BE | Devise + JWT | Authentication |
| AuthZ | Pundit | Authorization |
| Database | PostgreSQL 16 | Main database |
| Cache | Redis 7 | Cache + PubSub |
| Jobs | Sidekiq | Background jobs |
| Search | pg_search | Full-text search |
| Files | AWS S3 | File storage |
| Email | ActionMailer + Mailgun | Email delivery |
| SMS | Twilio | SMS notifications |
| Payment | Stripe | Online payment |
| Monitor | Sentry | Error tracking |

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

👤 Module1- Staff Invitation Flow (THIẾU - cần thêm)
│   │   Lý do: Doctor cần có account trước khi tạo DoctorProfile
│   │
│   ├── Admin tạo Staff account
│   │   ├── POST /api/v1/users (Admin only)
│   │   ├── Params: email, first_name, last_name, role, clinic_id
│   │   ├── Auto generate invitation_token (expires 48h)
│   │   └── Gửi invitation email (ActionMailer)
│   │
│   ├── Staff nhận email → Set password
│   │   ├── GET/api/v1/auth/invitation?token=xxx  (validate token)
│   │   └── POST /api/v1/auth/accept_invitation     (set password)
│   │
│   └── Deactivate Staff
│       └── PATCH /api/v1/users/:id/deactivate (Admin)
│
🏢 Module2- Clinic Management (HOÀN THIỆN - Tuần 3 đầu)
│   │
│   ├── Room Management
│   │   ├── CRUD Room (Phòng 101, 102...)
│   │   ├── Room type (examination/surgery/lab)
│   │   ├── Room status (available/occupied/maintenance)
│   │   └── Room assign cho appointment
│   │
│   ├── Working Hours
│   │   ├── CRUD giờ làm việc theo thứ (Mon-Sun)
│   │   ├── Opentime/Closetimeperday
│   │   ├── Slot duration config (15/20/30/45/60 phút)
│   │   ├── Max appointments per slot
│   │   └── Closed days (clinic không mở)
│   │
│   ├── Holiday Management
│   │   ├── CRUD ngày lễ/nghỉ của clinic
│   │   ├── Recurring holidays (Tết, lễ hàng năm)
│   │   ├── One-time closure
│   │   └── Auto block slots vào ngày nghỉ
│   │
│   └── Service Catalog
│       ├── CRUD dịch vụ khám (Khám tổng quát, Tim mạch...)
│       ├── Giá dịch vụ (base price)
│       ├── Duration mặc định của dịch vụ
│       ├── Gắn dịch vụ với Department
│       └── Active/Inactive service
│
👨‍⚕️ Module3- Doctor Management (Tuần 3)
│─── DoctorProfile CRUD (chuyên khoa, bằng cấp, fee)
│   ├── Doctor Schedule (weekly, room assign)
│   ├── Slot Generation (GenerateSlotsJob - daily, 30 ngày)
│   ├── Day-off Request (approve → block slots + notify)
│   ├── Availability Status (available/busy/on_leave/offline)
│   ├── Rating & Review (1-5 sao, patient only)
│   └── Doctor Statistics (patients, rating, revenue)
│   │
│   ├── DoctorProfile CRUD
│   │   ├── Tạo profile sau khi có account
│   │   ├── Thông tin: chuyên khoa, bằng cấp, kinh nghiệm
│   │   ├── Gắn với Department + Clinic
│   │   ├── Bio, avatar, consultation fee
│   │   └── Certificate upload (ActiveStorage)
│   │
│   ├── Doctor Schedule (phụ thuộc Working Hours)
│   │   ├── Admin/Doctor tạo lịch làm việc
│   │   ├── Theo tuần (recurring) hoặc theo ngày cụ thể
│   │   ├── Assign Room cho từng shift
│   │   ├── Max patients perday
│   │   └── Validate: không vượt clinic working hours
│   │
│   ├── Slot Generation (AUTO - Background Job)
│   │   ├── GenerateSlotsJob chạy mỗi ngày
│   │   ├── Dựa trên Doctor Schedule + Working Hours
│   │   ├── Trừ Holiday +Day-off
│   │   ├── Tạo appointment_slots records
│   │   └── Generate trước 30 ngày
│   │
│   ├── Day-off Request
│   │   ├── Doctor tạo đơn xin nghỉ
│   │   ├── Admin approve/reject
│   │   ├── Khi approve → block slots ngày đó
│   │   └── Notify bệnh nhân đã đặt lịch (Noticed)
│   │
│   ├── Availability Status
│   │   ├── available / busy / on_leave / offline
│   │   └── Real-timeupdate (ActionCable)
│   │
│   ├── Rating & Review
│   │   ├── Patient đánh giá sau khi khám
│   │   ├── Rating 1-5 sao + comment
│   │   ├── Doctor không tự đánh giá mình
│   │   └── Aggregate rating trên profile
│   │
│   └── Doctor Statistics
│       ├── Tổng số bệnh nhân đã khám
│       ├── Rating trung bình
│       ├── Appointment completion rate
│       └── Revenue generated (for admin)
│
└── 📅 Module4- Appointment System (Tuần 4)
    │   Prerequisite: Slots đã được generate
    ├── 4. 📅 APPOINTMENT SYSTEM
│   ├── Booking Flow (hold slot 10 phút → book)
│   ├── Walk-in (Receptionist, không cần slot)
│   ├── Confirm/Reject → notify patient
│   ├── Reschedule/Cancel (free trước 24h)
│   ├── No-show (auto sau 30 phút, flag > 3 lần)
│   ├── Queue Management (check-in, queue number)
│   ├── Real-time (polling Phase 2, WebSocket Phase 5)
│   ├── Email Reminders (24h + 2h trước)
│   ├── AppointmentPolicy (Pundit)
│   └── Notifications (confirmed/cancelled/reminder)
    │
    ├── Appointment CRUD
    │   ├── Patient đặt lịch chọn slot available
    │   ├── Walk-in (Receptionist tạo, không cần slot)
    │   ├── Gắn với: Patient + Doctor + Clinic + Room + Slot
    │   └── Trạng thái: pending→confirmed→in_progress→completed/cancelled/no_show
    │
    ├── Booking Flow
    │   ├── GET/slots?doctor_id=&date= (xem slot available)
    │   ├── POST /appointments (đặt lịch → hold slot 10 phút)
    │   ├── Slot status: available/held/booked
    │   └── Release held slot nếu không confirm (Sidekiq job)
    │
    ├── Confirm / Reject (Receptionist/Doctor)
    │   ├── Notify patient khi confirmed/rejected
    │   ├── Rejected → giải phóng slot
    │   └── Confirmed → gửi reminder email
    │
    ├── Reschedule / Cancel
    │   ├── Patient cancel trước 24h (policy)
    │   ├── Doctor cancel → notify patient + giải phóng slot
    │   ├── Reschedule → đổi slot mới
    │   └── Refund logic nếu đã thanh toán
    │
    ├── No-show Handling
    │   ├── Sau giờ hẹn 30 phút không đến → auto no_show
    │   ├── Track no-show count per patient
    │   └── Flag patient nếu no-show>3 lần
    │
    ├── Queue Management
    │   ├── Mỗi appointment có queue number
    │   ├── Receptionist check-in bệnh nhân
    │   ├── Current queue number display
    │   └── Estimated wait time calculation
    │
    ├── Real-time Features (ActionCable)
    │   ├── Slot availability broadcast
    │   ├── Queue number update
    │   └── Waiting room status
    │
    ├── Email Reminders (Sidekiq)
    │   ├── 24h trước: reminder email
    │   ├── 2h trước: reminder email/SMS
    │   └── After appointment: feedback request
    │
    ├── AppointmentPolicy (Pundit)
    │   ├── Patient: chỉ xem/cancel appointment của mình
    │   ├── Doctor: xem appointment của mình, update status
    │   ├── Receptionist: full CRUD trong clinic
    │   └── Admin: full access trong clinic
    │
    └── Notifications (Noticed)
        ├── Appointment confirmed
        ├── Appointment reminder
        ├── Appointment cancelled
        ├── Doctor day-off → appointment bị dời
        └── Queue number called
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

## module mở rộng nếu đã hoàn thành các module chính trên
🔮 Module 16+: TELEMEDICINE
├── Video call bác sĩ - bệnh nhân (WebRTC)
├── Online consultation
├── E-prescription (đơn thuốc điện tử)
└── Digital health records sharing

🔮 Module 17: AI/ML INTEGRATION  
├── AI chẩn đoán hỗ trợ (symptom checker)
├── Drug interaction AI check
├── Appointment demand prediction
├── Fraud detection (bảo hiểm)
└── Medical image analysis (X-ray AI)

🔮 Module 18: PATIENT PORTAL
├── Mobile app (React Native)
├── Wearable device sync (Apple Watch, Fitbit)
├── Health tracking dashboard
├── Medication reminders
└── Family health management

🔮 Module 19: INSURANCE INTEGRATION
├── Kết nối bảo hiểm y tế (BHYT)
├── Auto claim submission
├── Insurance verification
└── Coverage check realtime

🔮 Module 20: MULTI-HOSPITAL NETWORK
├── Patient referral between hospitals
├── Shared medical records
├── Cross-clinic appointment
└── Central pharmacy network

🔮 Module 21: MARKETPLACE
├── Doctor marketplace (bác sĩ tự đăng ký)
├── Clinic directory public
├── Patient reviews public
└── Health package deals

🔮 Module 22: ANALYTICS ADVANCED
├── Predictive analytics
├── Population health management  
├── Disease outbreak detection
└── Resource optimization AI

🔮 Module 23: COMPLIANCE & SECURITY
├── HIPAA compliance (US market)
├── GDPR compliance (EU market)
├── Vietnam health data regulations
├── Blockchain medical records
└── Zero-knowledge encryption

🔮 Module 24: INTEGRATION HUB
├── HL7 FHIR standard
├── HIS/LIS/RIS integration
├── Government health portal
├── Third-party lab systems
└── Medical device integration (IoT)


1. Slot chỉ tồn tại nếu:

   - Clinic mở cửa ngày đó (working hours)
   - Không phải holiday
   - Doctor có schedule ngày đó
   - Doctor không có approved day-off
   - THIẾU: Roomphảiavailable (không bị double-book)
   - THIẾU: Slotchưaquá capacity (max_appointments_per_slot)
2. Appointment chỉ tạo được nếu:

   - Slot status = available
   - Patient chưa có appointment cùng giờ
   - Doctor chưa full slot
   - THIẾU: Patient không bị flag (no-show >3 lần → cần admin approve)
   - THIẾU: Appointment trong tương lai (không đặt ngày quá khứ)
   - THIẾU: Đặt trước tối thiểu X tiếng (ví dụ 2h trước)
3. Cancel policy:

   - Free cancel trước 24h
   - Late cancel → ghi nhận, ảnh hưởng reputation
   - THIẾU: Doctor cancel → KHÔNG ảnh hưởng reputation patient
   - THIẾU: System cancel (clinic đóng cửa) → auto notify + refund
4. Walk-in:

   - Không cần slot pre-generated
   - Receptionist tạo trực tiếp
   - Vẫn cần queue number

## Ý tưởng Có thể mở rộng thành B2B2C Platform:
Tier 1 - Hiện tại:
→ Admin/Doctor/Staff dùng dashboard quản lý
→ Patient dùng portal đặt lịch

Tier 2 - Mở rộng gần (Phase 3-6):
→ Multi-clinic: nhiều phòng khám cùng platform
→ Patient có profile xuyên suốt nhiều clinic
→ Hồ sơ bệnh án portable

Tier 3 - Mở rộng xa (sau Phase 6):
→ Marketplace: bác sĩ tự đăng ký như YouMed
→ Public doctor directory
→ Insurance integration (BHYT)
→ Telemedicine (video call)
→ AI symptom checker
→ Drug information library
→ Health news CMS

So sánh business model:
MediFlow hiện tại	YouMed	Mở rộng được không?
Mô hình	B2B SaaS	B2C Marketplace	✅ Có
Khách hàng	Clinic trả phí	User cuối	✅ Cả 2
Revenue	Subscription	Commission	✅ Cả 2
Content	Không	Có	✅ Phase sau
Drug info	Nội bộ	Public	✅ Phase sau
Multi-clinic	Có (multi-tenant)	Có	✅ Đã có nền

Architecture đã đúng:
✅ Multi-tenant (clinic_id trên mọi table)
✅ Role-based (6 roles, thêm được)
✅ API-first (thêm mobile app dễ)
✅ Service Layer (thêm business logic không break cũ)
✅ Background jobs (scale tốt)

Cần thêm để thành marketplace:
→ Public landing page (không cần login)
→ Doctor self-registration flow
→ Review/Rating system (đã có trong roadmap)
→ Payment per appointment (Stripe đã có)
→ Search/filter nâng cao (Phase 6)

## 👥 User Roles & Permissions

---

| Role             | Quyền hạn                                           |
| ---------------- | ----------------------------------------------------- |
| `super_admin`  | Toàn quyền hệ thống, quản lý tất cả clinics   |
| `admin`        | Quản lý 1 clinic cụ thể, quản lý staff          |
| `doctor`       | Xem lịch khám, tạo bệnh án, kê đơn thuốc     |
| `nurse`        | Hỗ trợ bác sĩ, cập nhật vital signs, kho thuốc |
| `receptionist` | Đặt lịch, tiếp nhận bệnh nhân, thanh toán     |
| `patient`      | Đặt lịch, xem hồ sơ cá nhân, chat bác sĩ     |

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

### ✅ Phase 1 - Foundation (Tuần 1-2) - HOÀN THÀNH

Backend:
  ✅ Rails 8.1 API + PostgreSQL + Redis
  ✅ Devise + JWT + JwtDenylist
  ✅ Rolify (6 roles) + Pundit
  ✅ Service Layer + Blueprinter + Pagy
  ✅ Rack::Attack + Lograge + Sentry
  ✅ Soft delete + Current attributes
  ✅ Audit logs + Noticed + RSpec + Seeds

  Module 1 - Auth: ✅ HOÀN THÀNH
  ✅ Đăng ký/Đăng nhập + JWT + JwtDenylist
  ✅ Quên/Reset/Đổi mật khẩu
  ✅ 6 Roles + OAuth Google + 2FA OTP
  ✅ Refresh Token + Account lockout
  ✅ Login device history
  ✅ Staff Invitation Flow (invite + accept + deactivate)

  Module 2 - Clinic: ✅ HOÀN THÀNH
  ✅ CRUD Clinic + Departments
  ✅ Room management
  ✅ Clinic working hours
  ✅ Holiday management
  ✅ Service catalog

  Module 3 - Doctor (cơ bản): ✅ HOÀN THÀNH
  ✅ DoctorProfile model + API
  ✅ DoctorSchedule model + API
  ✅ PatientProfile model

Frontend:
  ✅ Next.js 15 + TypeScript + shadcn/ui
  ✅ NextAuth.js + JWT + Axios
  ✅ React Query + Zustand
  ✅ Protected routes + Role-based middleware
  ✅ Login/Register UI
  ✅ Dashboard layout (Admin/Doctor/Staff)
  ✅ Patient Portal (tách riêng layout)
  ✅ Role-based sidebar

### ✅ Phase 2 - Appointment System (Tuần 3-4) - HOÀN THÀNH

Backend:
  Module 3 - Doctor (hoàn thiện):
  ✅ Slot Generation (GenerateSlotsJob)
  ✅ Day-off Request (approve/reject + block slots)
  ⚡ Availability status (TODO: ActionCable Phase 5)
  ✅ Rating & Review API
  ✅ Doctor statistics

  Module 4 - Appointment:
  ✅ Appointment CRUD + Walk-in
  ✅ Booking Flow (hold 10 phút → book)
  ✅ Confirm/Reject + Cancel/Reschedule
  ✅ No-show handling (NoShowCheckJob)
  ✅ Queue Management (checkin + queue number)
  ⚡ Real-time (polling 10s, TODO: WebSocket Phase 5)
  ✅ Email Reminders (24h + 2h jobs)
  ✅ AppointmentPolicy (Pundit)
  ✅ Notifications (Noticed)

Frontend:
  ✅ Settings: Working Hours, Rooms, Holidays, Service Catalog
  ✅ Appointments management (Admin/Receptionist)
  🔲 Doctor profiles listing
  ✅ Leave Requests (Doctor + Admin)
  ✅ Patient Portal: Book appointment (4 steps)
  ✅ Patient Portal: Appointments list
  ✅ Patient Portal: Home page
  ✅ Search doctors (by symptom/specialty)
  ✅ Swagger API docs

### Phase 3 - Medical Records (Tuần 5-6)

  Module 5 - Patient Management:
  🔲 PatientProfile CRUD API + UI
  🔲 Patient code (BN-YYYY-XXXX)
  🔲 Vital signs CRUD
  🔲 Guardian info
  🔲 Medical history view
  🔲 Patient portal: hồ sơ bệnh nhân UI

  Module 6 - Medical Record:
  🔲 Medical record CRUD
  🔲 ICD-10 code integration
  🔲 Prescription management
  🔲 Lab order creation
  🔲 File upload (ActiveStorage + S3)
  🔲 Follow-up reminder (Sidekiq)
  🔲 PDF export (Prawn)
  🔲 MedicalRecordPolicy

### Phase 4 - Pharmacy & Billing (Tuần 7-8)

  Module 7 - Pharmacy:
  🔲 Medicine categories + Supplier
  🔲 Medicine CRUD + Inventory
  🔲 Drug interaction check
  🔲 Low stock + Expiry alert (Sidekiq)
  🔲 Auto deduct khi kê đơn

  Module 8 - Billing:
  🔲 Auto bill generation
  🔲 Discount/VAT/Insurance
  🔲 Stripe + Cash payment
  🔲 Refund + Debt tracking
  🔲 Receipt PDF (Prawn)

### Phase 5 - Advanced Features (Tuần 9-10)

  Module 9 - Lab & Diagnostics:
  🔲 Lab test catalog + Lab order CRUD
  🔲 Sample tracking + Result upload
  🔲 Reference ranges + Critical alerts
  🔲 Patient notification

  Module 10 - Real-time (ActionCable):
  🔲 Upgrade appointment/slot/queue → WebSocket
    (thay thế polling 10s hiện tại)
  🔲 Chat bác sĩ - bệnh nhân
  🔲 Read receipts + Message attachments
  🔲 Live waiting room queue
  🔲 Notifications real-time push
  🔲 Online consultation status

  Module 12 - Notifications:
  🔲 Notification preferences UI
  🔲 Email (Mailgun integration)
  🔲 SMS (Twilio)
  🔲 In-app (Noticed UI)

### Phase 6 - Reports & Complete (Tuần 11-12)

  Module 11 - Reports & Analytics:
  🔲 Revenue reports (Groupdate)
  🔲 Doctor performance + Disease stats
  🔲 Excel (caxlsx) + PDF (Prawn)

  Module 13 - Search:
  🔲 Global search + pg_search full-text
  🔲 Doctor/Patient/Medical record search

  Module 14 - Staff Management:
  🔲 Shift scheduling + Leave + Attendance

  Module 15 - Audit & Compliance:
  🔲 Data access logs + Change history
  🔲 Patient data export (GDPR)

  Module 3 - Doctor (hoàn thiện Phase 6):
  🔲 Rating & Review API + UI
  🔲 Doctor statistics dashboard

Deploy:
  🔲 Docker setup
  🔲 Kamal deploy config
  🔲 Full RSpec coverage (>80%)

## Project Structure
tree mediflow-api/ -L 4 --dirsfirst -I '.git|log|tmp|node_modules|vendor/bundle|storage|public/packs|coverage|.cache|*.log|*.pid'
mediflow/
mediflow-api/
├── app
│   ├── channels
│   │   └── application_cable
│   │       ├── channel.rb
│   │       └── connection.rb
│   ├── controllers
│   │   ├── api
│   │   │   └── v1
│   │   ├── concerns
│   │   └── application_controller.rb
│   ├── jobs
│   │   ├── application_job.rb
│   │   ├── appointment_reminder_24h_job.rb
│   │   ├── appointment_reminder_2h_job.rb
│   │   ├── generate_slots_job.rb
│   │   ├── no_show_check_job.rb
│   │   └── release_held_slot_job.rb
│   ├── lib
│   │   └── custom_failure_app.rb
│   ├── mailers
│   │   ├── application_mailer.rb
│   │   ├── appointment_mailer.rb
│   │   └── user_mailer.rb
│   ├── models
│   │   ├── concerns
│   │   │   ├── auditable.rb
│   │   │   ├── searchable.rb
│   │   │   └── statusable.rb
│   │   ├── application_record.rb
│   │   ├── appointment.rb
│   │   ├── appointment_slot.rb
│   │   ├── audit_log.rb
│   │   ├── clinic_holiday.rb
│   │   ├── clinic.rb
│   │   ├── clinic_working_hour.rb
│   │   ├── current.rb
│   │   ├── department.rb
│   │   ├── doctor_profile.rb
│   │   ├── doctor_rating.rb
│   │   ├── doctor_schedule.rb
│   │   ├── jwt_denylist.rb
│   │   ├── leave_request.rb
│   │   ├── login_history.rb
│   │   ├── notification.rb
│   │   ├── patient_profile.rb
│   │   ├── role.rb
│   │   ├── room.rb
│   │   ├── service_catalog.rb
│   │   └── user.rb
│   ├── notifications
│   │   ├── appointment_cancelled_notification.rb
│   │   ├── appointment_confirmed_notification.rb
│   │   ├── appointment_reminder_notification.rb
│   │   └── doctor_leave_notification.rb
│   ├── policies
│   │   ├── application_policy.rb
│   │   ├── appointment_policy.rb
│   │   ├── clinic_policy.rb
│   │   ├── department_policy.rb
│   │   ├── doctor_profile_policy.rb
│   │   ├── doctor_rating_policy.rb
│   │   ├── leave_request_policy.rb
│   │   ├── room_policy.rb
│   │   ├── service_catalog_policy.rb
│   │   └── user_policy.rb
│   ├── serializers
│   │   ├── appointment_serializer.rb
│   │   ├── appointment_slot_serializer.rb
│   │   ├── base_serializer.rb
│   │   ├── clinic_holiday_serializer.rb
│   │   ├── clinic_serializer.rb
│   │   ├── clinic_working_hour_serializer.rb
│   │   ├── department_serializer.rb
│   │   ├── doctor_profile_serializer.rb
│   │   ├── doctor_rating_serializer.rb
│   │   ├── leave_request_serializer.rb
│   │   ├── patient_profile_serializer.rb
│   │   ├── room_serializer.rb
│   │   ├── service_catalog_serializer.rb
│   │   └── user_serializer.rb
│   ├── services
│   │   ├── appointments
│   │   │   ├── cancel_appointment_service.rb
│   │   │   ├── confirm_appointment_service.rb
│   │   │   ├── create_appointment_service.rb
│   │   │   ├── create_walkin_service.rb
│   │   │   └── reschedule_appointment_service.rb
│   │   ├── auth
│   │   │   ├── oauth_service.rb
│   │   │   ├── refresh_token_service.rb
│   │   │   └── two_factor_service.rb
│   │   ├── clinics
│   │   │   ├── create_clinic_service.rb
│   │   │   ├── create_room_service.rb
│   │   │   ├── delete_clinic_service.rb
│   │   │   ├── update_clinic_service.rb
│   │   │   └── upsert_working_hours_service.rb
│   │   ├── departments
│   │   │   └── create_department_service.rb
│   │   ├── doctors
│   │   │   ├── approve_leave_request_service.rb
│   │   │   ├── create_leave_request_service.rb
│   │   │   ├── create_rating_service.rb
│   │   │   └── generate_slots_service.rb
│   │   ├── users
│   │   │   ├── accept_invitation_service.rb
│   │   │   ├── assign_role_service.rb
│   │   │   ├── delete_user_service.rb
│   │   │   ├── invite_staff_service.rb
│   │   │   └── update_user_service.rb
│   │   └── application_service.rb
│   └── views
│       ├── appointment_mailer
│       │   ├── cancelled_email.html.erb
│       │   ├── confirmed_email.html.erb
│       │   ├── leave_cancelled_email.html.erb
│       │   └── reminder_email.html.erb
│       ├── layouts
│       │   ├── mailer.html.erb
│       │   └── mailer.text.erb
│       └── user_mailer
│           ├── invitation_email.html.erb
│           └── send_otp_email.html.erb
├── bin
│   ├── brakeman
│   ├── bundler-audit
│   ├── ci
│   ├── dev
│   ├── docker-entrypoint
│   ├── jobs
│   ├── kamal
│   ├── rails
│   ├── rake
│   ├── rubocop
│   ├── setup
│   └── thrust
├── config
│   ├── environments
│   │   ├── development.rb
│   │   ├── production.rb
│   │   └── test.rb
│   ├── initializers
│   │   ├── cors.rb
│   │   ├── devise.rb
│   │   ├── filter_parameter_logging.rb
│   │   ├── inflections.rb
│   │   ├── lograge.rb
│   │   ├── pagy.rb
│   │   ├── rack_attack.rb
│   │   ├── redis.rb
│   │   ├── rolify.rb
│   │   ├── rswag_api.rb
│   │   ├── rswag_ui.rb
│   │   └── sidekiq.rb
│   ├── locales
│   │   ├── devise.en.yml
│   │   └── en.yml
│   ├── application.rb
│   ├── boot.rb
│   ├── bundler-audit.yml
│   ├── cable.yml
│   ├── cache.yml
│   ├── ci.rb
│   ├── credentials.yml.enc
│   ├── database.yml
│   ├── deploy.yml
│   ├── environment.rb
│   ├── master.key
│   ├── puma.rb
│   ├── queue.yml
│   ├── recurring.yml
│   ├── routes.rb
│   ├── sidekiq.yml
│   └── storage.yml
├── db
│   ├── migrate
│   │   ├── 20260414091928_create_clinics.rb
│   │   ├── 20260414092027_devise_create_users.rb
│   │   ├── 20260414092035_rolify_create_roles.rb
│   │   ├── 20260414092045_create_departments.rb
│   │   ├── 20260414092054_create_doctor_profiles.rb
│   │   ├── 20260414092101_create_patient_profiles.rb
│   │   ├── 20260414092114_create_audit_logs.rb
│   │   ├── 20260414094024_create_notifications.rb
│   │   ├── 20260414094232_create_jwt_denylists.rb
│   │   ├── 20260414095734_create_rooms.rb
│   │   ├── 20260414095740_create_clinic_working_hours.rb
│   │   ├── 20260415021102_fix_users_table.rb
│   │   ├── 20260415041216_fix_doctor_profiles_department_nullable.rb
│   │   ├── 20260415041246_fix_jwt_denylists_constraints.rb
│   │   ├── 20260415041306_fix_rooms_department_nullable.rb
│   │   ├── 20260415041328_fix_clinics_status_default.rb
│   │   ├── 20260415041755_fix_jti_default_value.rb
│   │   ├── 20260415041909_remove_jti_from_users.rb
│   │   ├── 20260415072023_add_lockable_to_users.rb
│   │   ├── 20260415072500_create_login_histories.rb
│   │   ├── 20260415072925_add2fa_to_users.rb
│   │   ├── 20260415084946_add_oauth_to_users.rb
│   │   ├── 20260417031115_create_clinic_holidays.rb
│   │   ├── 20260417031116_create_service_catalogs.rb
│   │   ├── 20260417031117_add_invitation_fields_to_users.rb
│   │   ├── 20260417031118_create_doctor_schedules.rb
│   │   ├── 20260417031119_create_appointment_slots.rb
│   │   ├── 20260417031120_create_appointments.rb
│   │   ├── 20260417031121_create_leave_requests.rb
│   │   ├── 20260417031547_add_missing_columns_to_rooms.rb
│   │   ├── 20260417031548_add_missing_columns_to_clinic_working_hours.rb
│   │   ├── 20260417061341_add_is_flagged_to_users.rb
│   │   └── 20260421090005_create_doctor_ratings.rb
│   ├── cable_schema.rb
│   ├── cache_schema.rb
│   ├── queue_schema.rb
│   ├── schema.rb
│   └── seeds.rb
├── lib
│   └── tasks
├── public
│   └── robots.txt
├── script
├── spec
│   ├── channels
│   │   └── application_cable
│   │       └── connection_spec.rb
│   ├── factories
│   │   ├── appointment_slots.rb
│   │   ├── appointments.rb
│   │   ├── audit_logs.rb
│   │   ├── clinic_holidays.rb
│   │   ├── clinics.rb
│   │   ├── clinic_working_hours.rb
│   │   ├── departments.rb
│   │   ├── doctor_profiles.rb
│   │   ├── doctor_ratings.rb
│   │   ├── doctor_schedules.rb
│   │   ├── jwt_denylists.rb
│   │   ├── leave_requests.rb
│   │   ├── login_histories.rb
│   │   ├── notifications.rb
│   │   ├── patient_profiles.rb
│   │   ├── roles.rb
│   │   ├── rooms.rb
│   │   ├── service_catalogs.rb
│   │   └── users.rb
│   ├── jobs
│   │   ├── application_job_spec.rb
│   │   ├── appointment_reminder_24h_job_spec.rb
│   │   ├── appointment_reminder_2h_job_spec.rb
│   │   ├── generate_slots_job_spec.rb
│   │   ├── no_show_check_job_spec.rb
│   │   └── release_held_slot_job_spec.rb
│   ├── mailers
│   │   ├── application_mailer_spec.rb
│   │   ├── appointment_mailer_spec.rb
│   │   └── user_mailer_spec.rb
│   ├── models
│   │   ├── concerns
│   │   │   ├── auditable_spec.rb
│   │   │   └── searchable_spec.rb
│   │   ├── appointment_slot_spec.rb
│   │   ├── appointment_spec.rb
│   │   ├── audit_log_spec.rb
│   │   ├── clinic_holiday_spec.rb
│   │   ├── clinic_spec.rb
│   │   ├── clinic_working_hour_spec.rb
│   │   ├── current_spec.rb
│   │   ├── department_spec.rb
│   │   ├── doctor_profile_spec.rb
│   │   ├── doctor_rating_spec.rb
│   │   ├── doctor_schedule_spec.rb
│   │   ├── jwt_denylist_spec.rb
│   │   ├── leave_request_spec.rb
│   │   ├── login_history_spec.rb
│   │   ├── notification_spec.rb
│   │   ├── patient_profile_spec.rb
│   │   ├── role_spec.rb
│   │   ├── room_spec.rb
│   │   └── user_spec.rb
│   ├── notifications
│   │   ├── appointment_confirmed_notification_spec.rb
│   │   ├── appointment_reminder_notification_spec.rb
│   │   └── doctor_leave_notification_spec.rb
│   ├── policies
│   │   ├── application_policy_spec.rb
│   │   ├── appointment_policy_spec.rb
│   │   ├── clinic_policy_spec.rb
│   │   ├── department_policy_spec.rb
│   │   ├── doctor_profile_policy_spec.rb
│   │   ├── doctor_rating_policy_spec.rb
│   │   ├── leave_request_policy_spec.rb
│   │   ├── room_policy_spec.rb
│   │   ├── service_catalog_policy_spec.rb
│   │   └── user_policy_spec.rb
│   ├── serializers
│   │   ├── appointment_serializer_spec.rb
│   │   ├── appointment_slot_serializer_spec.rb
│   │   ├── base_serializer_spec.rb
│   │   ├── clinic_holiday_serializer_spec.rb
│   │   ├── clinic_serializer_spec.rb
│   │   ├── clinic_working_hour_serializer_spec.rb
│   │   ├── department_serializer_spec.rb
│   │   ├── doctor_profile_serializer_spec.rb
│   │   ├── doctor_rating_serializer_spec.rb
│   │   ├── leave_request_serializer_spec.rb
│   │   ├── patient_profile_serializer_spec.rb
│   │   ├── room_serializer_spec.rb
│   │   ├── service_catalog_serializer_spec.rb
│   │   └── user_serializer_spec.rb
│   ├── services
│   │   ├── appointments
│   │   │   ├── cancel_appointment_service_spec.rb
│   │   │   ├── confirm_appointment_service_spec.rb
│   │   │   ├── create_appointment_service_spec.rb
│   │   │   ├── create_walkin_service_spec.rb
│   │   │   └── reschedule_appointment_service_spec.rb
│   │   ├── auth
│   │   │   ├── oauth_service_spec.rb
│   │   │   ├── refresh_token_service_spec.rb
│   │   │   └── two_factor_service_spec.rb
│   │   ├── clinics
│   │   │   ├── create_clinic_service_spec.rb
│   │   │   ├── create_room_service_spec.rb
│   │   │   ├── delete_clinic_service_spec.rb
│   │   │   ├── update_clinic_service_spec.rb
│   │   │   └── upsert_working_hours_service_spec.rb
│   │   ├── doctors
│   │   │   ├── approve_leave_request_service_spec.rb
│   │   │   ├── create_leave_request_service_spec.rb
│   │   │   ├── create_rating_service_spec.rb
│   │   │   └── generate_slots_service_spec.rb
│   │   ├── users
│   │   │   ├── accept_invitation_service_spec.rb
│   │   │   ├── assign_role_service_spec.rb
│   │   │   ├── create_department_service_spec.rb
│   │   │   ├── delete_user_service_spec.rb
│   │   │   ├── invite_staff_service_spec.rb
│   │   │   └── update_user_service_spec.rb
│   │   └── application_service_spec.rb
│   ├── support
│   │   ├── factory_helpers.rb
│   │   └── request_helpers.rb
│   ├── rails_helper.rb
│   └── spec_helper.rb
├── swagger
│   └── v1
│       └── swagger.yaml
├── vendor
├── be_code_review.txt
├── be_code_unittest_review.txt
├── check_all_source
├── CLAUDE.md
├── config.ru
├── Dockerfile
├── fe_code_review.txt
├── Gemfile
├── Gemfile.lock
├── Rakefile
└── README.md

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
