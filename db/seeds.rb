# frozen_string_literal: true

puts '🌱 Starting seed...'

# ─── Roles ──────────────────────────────────────────
puts '→ Creating roles...'
%w[super_admin admin doctor nurse receptionist patient].each do |role|
  Role.find_or_create_by!(name: role)
end
puts "   ✓ #{Role.count} roles created"

# ─── Super Admin ────────────────────────────────────
puts '→ Creating super admin...'
super_admin = User.find_or_initialize_by(email: 'superadmin@mediflow.com')
super_admin.assign_attributes(
  first_name: 'Super',
  last_name: 'Admin',
  password: 'Admin@123456',
  password_confirmation: 'Admin@123456',
  status: :active
)
super_admin.save!
super_admin.add_role(:super_admin) unless super_admin.has_role?(:super_admin)
puts "   ✓ Super admin created: #{super_admin.email}"

# ─── Sample Clinic ──────────────────────────────────
puts '→ Creating sample clinic...'
clinic = Clinic.find_or_create_by!(slug: 'mediflow-clinic') do |c|
  c.name        = 'MediFlow Clinic'
  c.phone       = '0901234567'
  c.email       = 'clinic@mediflow.com'
  c.address     = '123 Nguyen Hue Street'
  c.city        = 'Ho Chi Minh City'
  c.status      = :active
  c.description = 'Phòng khám đa khoa MediFlow'
  c.settings    = {
    'booking_advance_days' => 30,
    'slot_duration_minutes' => 30,
    'max_patients_per_slot' => 1
  }
end
puts "   ✓ Clinic created: #{clinic.name}"

# ─── Clinic Working Hours ───────────────────────────
puts '→ Creating clinic working hours...'
working_hours_data = [
  { day_of_week: :sunday,    open_time: '08:00', close_time: '12:00', is_closed: true  },
  { day_of_week: :monday,    open_time: '08:00', close_time: '17:00', is_closed: false },
  { day_of_week: :tuesday,   open_time: '08:00', close_time: '17:00', is_closed: false },
  { day_of_week: :wednesday, open_time: '08:00', close_time: '17:00', is_closed: false },
  { day_of_week: :thursday,  open_time: '08:00', close_time: '17:00', is_closed: false },
  { day_of_week: :friday,    open_time: '08:00', close_time: '17:00', is_closed: false },
  { day_of_week: :saturday,  open_time: '08:00', close_time: '12:00', is_closed: false },
]
working_hours_data.each do |wh|
  clinic.clinic_working_hours.find_or_create_by!(day_of_week: wh[:day_of_week]) do |cwh|
    cwh.open_time  = wh[:open_time]
    cwh.close_time = wh[:close_time]
    cwh.is_closed  = wh[:is_closed]
  end
end
puts "   ✓ Working hours created"

# ─── Departments ────────────────────────────────────
puts '→ Creating departments...'
departments_data = [
  { name: 'Internal Medicine', code: 'IM' },
  { name: 'Cardiology',        code: 'CARD' },
  { name: 'Pediatrics',        code: 'PED' },
  { name: 'Orthopedics',       code: 'ORTH' },
  { name: 'Dermatology',       code: 'DERM' },
]
departments_data.each do |dept_data|
  clinic.departments.find_or_create_by!(code: dept_data[:code]) do |d|
    d.name   = dept_data[:name]
    d.status = :active
  end
end
puts "   ✓ #{clinic.departments.count} departments created"

# ─── Admin ──────────────────────────────────────────
puts '→ Creating clinic admin...'
admin = User.find_or_initialize_by(email: 'admin@mediflow.com')
admin.assign_attributes(
  first_name: 'Clinic',
  last_name:  'Admin',
  password:   'Admin@123456',
  password_confirmation: 'Admin@123456',
  status: :active,
  clinic: clinic
)
admin.save!
admin.add_role(:admin) unless admin.has_role?(:admin)
puts "   ✓ Admin created: #{admin.email}"

# ─── Doctor ─────────────────────────────────────────
puts '→ Creating sample doctor...'
doctor_user = User.find_or_initialize_by(email: 'doctor@mediflow.com')
doctor_user.assign_attributes(
  first_name: 'Nguyen',
  last_name:  'Van Doctor',
  password:   'Admin@123456',
  password_confirmation: 'Admin@123456',
  status: :active,
  clinic: clinic,
  gender: :male,
  phone:  '0901111111'
)
doctor_user.save!
doctor_user.add_role(:doctor) unless doctor_user.has_role?(:doctor)

dept = clinic.departments.find_by!(code: 'IM')
DoctorProfile.find_or_create_by!(user: doctor_user) do |dp|
  dp.clinic               = clinic
  dp.department           = dept
  dp.specialization       = 'Internal Medicine'
  dp.license_number       = 'VN-DOC-001'
  dp.years_of_experience  = 10
  dp.consultation_fee     = 300_000
  dp.bio                  = 'Bác sĩ chuyên khoa Nội với 10 năm kinh nghiệm'
  dp.status               = :active
end
puts "   ✓ Doctor created: #{doctor_user.email}"

# ─── Nurse ──────────────────────────────────────────
puts '→ Creating sample nurse...'
nurse_user = User.find_or_initialize_by(email: 'nurse@mediflow.com')
nurse_user.assign_attributes(
  first_name: 'Le',
  last_name:  'Thi Nurse',
  password:   'Admin@123456',
  password_confirmation: 'Admin@123456',
  status: :active,
  clinic: clinic,
  gender: :female,
  phone:  '0902222222'
)
nurse_user.save!
nurse_user.add_role(:nurse) unless nurse_user.has_role?(:nurse)
puts "   ✓ Nurse created: #{nurse_user.email}"

# ─── Receptionist ───────────────────────────────────
puts '→ Creating sample receptionist...'
receptionist_user = User.find_or_initialize_by(email: 'receptionist@mediflow.com')
receptionist_user.assign_attributes(
  first_name: 'Pham',
  last_name:  'Van Receptionist',
  password:   'Admin@123456',
  password_confirmation: 'Admin@123456',
  status: :active,
  clinic: clinic,
  gender: :male,
  phone:  '0903333333'
)
receptionist_user.save!
receptionist_user.add_role(:receptionist) unless receptionist_user.has_role?(:receptionist)
puts "   ✓ Receptionist created: #{receptionist_user.email}"

# ─── Patient ────────────────────────────────────────
puts '→ Creating sample patient...'
patient_user = User.find_or_initialize_by(email: 'patient@mediflow.com')
patient_user.assign_attributes(
  first_name: 'Tran',
  last_name:  'Thi Patient',
  password:   'Admin@123456',
  password_confirmation: 'Admin@123456',
  status: :active,
  gender: :female,
  phone:  '0904444444',
  date_of_birth: '1990-01-01'
)
patient_user.save!
patient_user.add_role(:patient) unless patient_user.has_role?(:patient)

PatientProfile.find_or_create_by!(user: patient_user) do |pp|
  pp.blood_type               = 'O+'
  pp.emergency_contact_name   = 'Tran Van A'
  pp.emergency_contact_phone  = '0987654321'
  pp.allergies                = 'Penicillin'
  pp.chronic_diseases         = 'None'
end
puts "   ✓ Patient created: #{patient_user.email}"

# ─── Summary ────────────────────────────────────────
puts ''
puts '✅ Seed completed!'
puts ''
puts '📋 Test accounts (password: Admin@123456):'
puts '   SuperAdmin   : superadmin@mediflow.com'
puts '   Admin        : admin@mediflow.com'
puts '   Doctor       : doctor@mediflow.com'
puts '   Nurse        : nurse@mediflow.com'
puts '   Receptionist : receptionist@mediflow.com'
puts '   Patient      : patient@mediflow.com'
puts ''
puts '🏥 Clinic: MediFlow Clinic (mediflow-clinic)'
puts "   Departments: #{clinic.departments.count}"
puts "   Working hours: #{clinic.clinic_working_hours.count} days configured"