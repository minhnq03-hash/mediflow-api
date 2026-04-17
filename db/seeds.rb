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
  { day_of_week: 0, open_time: '08:00', close_time: '12:00', is_open: false },
  { day_of_week: 1, open_time: '08:00', close_time: '17:00', is_open: true  },
  { day_of_week: 2, open_time: '08:00', close_time: '17:00', is_open: true  },
  { day_of_week: 3, open_time: '08:00', close_time: '17:00', is_open: true  },
  { day_of_week: 4, open_time: '08:00', close_time: '17:00', is_open: true  },
  { day_of_week: 5, open_time: '08:00', close_time: '17:00', is_open: true  },
  { day_of_week: 6, open_time: '08:00', close_time: '12:00', is_open: true  },
]

working_hours_data.each do |wh|
  clinic.clinic_working_hours.find_or_create_by!(day_of_week: wh[:day_of_week]) do |cwh|
    cwh.open_time    = wh[:open_time]
    cwh.close_time   = wh[:close_time]
    cwh.is_open      = wh[:is_open]
    cwh.slot_duration = 30
    cwh.max_per_slot  = 1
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

puts '── Phase 2 Seeds ──────────────────────────────'

clinic = Clinic.first

# Working Hours: Mon-Sat 8:00-17:00, 30 min slots
(1..6).each do |day|
  clinic.clinic_working_hours.find_or_create_by!(day_of_week: day) do |wh|
    wh.open_time     = '08:00'
    wh.close_time    = '17:00'
    wh.slot_duration = 30
    wh.max_per_slot  = 1
    wh.is_open       = true
  end
end
# Sunday closed
clinic.clinic_working_hours.find_or_create_by!(day_of_week: 0) do |wh|
  wh.open_time     = '08:00'
  wh.close_time    = '12:00'
  wh.slot_duration = 30
  wh.max_per_slot  = 1
  wh.is_open       = false
end

# Rooms
%w[101 102 103].each_with_index do |name, i|
  clinic.rooms.find_or_create_by!(name: "Room #{name}") do |r|
    r.room_type = i == 2 ? 'lab' : 'examination'
    r.status    = 'available'
  end
end

# Holidays
[
  { name: "New Year's Day", date: Date.new(Date.current.year + 1, 1, 1)  },
  { name: 'Liberation Day', date: Date.new(Date.current.year,      4, 30) },
  { name: 'Labor Day',      date: Date.new(Date.current.year,      5, 1)  },
  { name: 'National Day',   date: Date.new(Date.current.year,      9, 2)  }
].each do |h|
  clinic.clinic_holidays.find_or_create_by!(name: h[:name]) do |holiday|
    holiday.date         = h[:date]
    holiday.recurring    = true
    holiday.holiday_type = 'recurring'
  end
end


# Service Catalogs
department = clinic.departments.first
[
  { name: 'General Checkup',    base_price: 200_000, duration: 30 },
  { name: 'Cardiology Consult', base_price: 500_000, duration: 45 },
  { name: 'Blood Test',         base_price: 150_000, duration: 15 }
].each do |attrs|
  clinic.service_catalogs.find_or_create_by!(name: attrs[:name]) do |s|
    s.base_price   = attrs[:base_price]
    s.duration     = attrs[:duration]
    s.department   = department
    s.status       = 'active'
  end
end

# Doctor Schedules & Slots
puts '→ Creating doctor schedule for primary sample doctor...'
doctor = User.find_by(email: 'doctor@mediflow.com')
room   = clinic.rooms.first

if doctor&.doctor_profile
  (1..5).each do |day|
    doctor.doctor_profile.doctor_schedules.find_or_create_by!(day_of_week: day) do |s|
      s.start_time     = '08:00'
      s.end_time       = '17:00'
      s.room           = room
      s.max_patients   = 16
      s.effective_from = Date.current
      s.is_active      = true
    end
  end

  7.times do |i|
    Doctors::GenerateSlotsService.call(
      doctor_profile: doctor.doctor_profile,
      date: Date.current + i.days
    )
  end

  puts "   ✓ Schedule & slots generated for #{doctor.email}"
end

puts '── Phase 2 Seeds Done ─────────────────────────'

# ─── Completed Appointment for Rating Test ──────────
puts '→ Creating completed appointment for rating test...'
patient = User.find_by(email: 'patient@mediflow.com')
doctor  = User.find_by(email: 'doctor@mediflow.com')

if patient && doctor&.doctor_profile
  [
    { date: Date.current - 3.days, time: '09:00', notes: 'Khám tổng quát định kỳ' },
    { date: Date.current - 7.days, time: '10:00', notes: 'Tái khám nội khoa'       }
  ].each do |attrs|
    next if Appointment.exists?(
      patient:        patient,
      doctor_profile: doctor.doctor_profile,
      scheduled_date: attrs[:date],
      scheduled_time: attrs[:time]
    )

    appt = Appointment.new(
      patient:           patient,
      doctor_profile:    doctor.doctor_profile,
      clinic:            clinic,
      scheduled_date:    attrs[:date],
      scheduled_time:    attrs[:time],
      status:            :completed,
      appointment_type:  :scheduled,
      notes:             attrs[:notes],
      checked_in_at:     attrs[:date].to_time + attrs[:time].split(':').first.to_i.hours
    )
    appt.save!(validate: false)  # ✅ bypass scheduled_in_future validation
  end

  puts "   ✓ Completed appointments created"
  puts "   → Login patient@mediflow.com → Portal → Lịch hẹn → Tab 'Đã qua' → Đánh giá"
end

# ─── Additional Doctors For Search Test ─────────────────
puts '→ Creating additional doctors for specialty search...'

additional_doctors_data = [
  {
    email: 'neurology@mediflow.com',
    first_name: 'Tran',
    last_name: 'Thi Neurology',
    gender: :female,
    phone: '0905550001',
    specialization: 'Neurology',
    license_number: 'VN-DOC-NEU-001',
    years_of_experience: 12,
    consultation_fee: 450_000,
    bio: 'Bác sĩ chuyên khoa Thần kinh, khám đau đầu, chóng mặt, mất ngủ và các rối loạn thần kinh.',
    department_code: 'IM'
  },
  {
    email: 'gastro@mediflow.com',
    first_name: 'Le',
    last_name: 'Van Gastro',
    gender: :male,
    phone: '0905550002',
    specialization: 'Gastroenterology',
    license_number: 'VN-DOC-GAS-001',
    years_of_experience: 9,
    consultation_fee: 400_000,
    bio: 'Bác sĩ chuyên khoa Tiêu hóa, khám đau bụng, buồn nôn, nôn mửa, trào ngược và rối loạn tiêu hóa.',
    department_code: 'IM'
  },
  {
    email: 'pulmo@mediflow.com',
    first_name: 'Pham',
    last_name: 'Thi Pulmo',
    gender: :female,
    phone: '0905550003',
    specialization: 'Pulmonology',
    license_number: 'VN-DOC-PUL-001',
    years_of_experience: 11,
    consultation_fee: 420_000,
    bio: 'Bác sĩ chuyên khoa Hô hấp, khám ho, khó thở, viêm phổi, hen và bệnh lý đường hô hấp.',
    department_code: 'IM'
  },
  {
    email: 'derma@mediflow.com',
    first_name: 'Vo',
    last_name: 'Minh Derma',
    gender: :male,
    phone: '0905550004',
    specialization: 'Dermatology',
    license_number: 'VN-DOC-DER-001',
    years_of_experience: 8,
    consultation_fee: 350_000,
    bio: 'Bác sĩ chuyên khoa Da liễu, khám mụn, dị ứng, nổi mẩn đỏ, ngứa và các bệnh lý về da.',
    department_code: 'DERM'
  },
  {
    email: 'cardio@mediflow.com',
    first_name: 'Nguyen',
    last_name: 'Minh Cardio',
    gender: :male,
    phone: '0905550005',
    specialization: 'Cardiology',
    license_number: 'VN-DOC-CAR-001',
    years_of_experience: 14,
    consultation_fee: 500_000,
    bio: 'Bác sĩ chuyên khoa Tim mạch, khám đau ngực, hồi hộp, tăng huyết áp và bệnh lý tim mạch.',
    department_code: 'CARD'
  },
  {
    email: 'pediatrics@mediflow.com',
    first_name: 'Hoang',
    last_name: 'Thi Pediatrics',
    gender: :female,
    phone: '0905550006',
    specialization: 'Pediatrics',
    license_number: 'VN-DOC-PED-001',
    years_of_experience: 10,
    consultation_fee: 320_000,
    bio: 'Bác sĩ chuyên khoa Nhi, khám sốt ở trẻ em, ho, nôn, tiêu chảy và các bệnh lý nhi khoa.',
    department_code: 'PED'
  },
  {
    email: 'ent@mediflow.com',
    first_name: 'Bui',
    last_name: 'Van ENT',
    gender: :male,
    phone: '0905550007',
    specialization: 'ENT',
    license_number: 'VN-DOC-ENT-001',
    years_of_experience: 7,
    consultation_fee: 330_000,
    bio: 'Bác sĩ Tai Mũi Họng, khám viêm họng, sổ mũi, nghẹt mũi, đau tai và bệnh lý tai mũi họng.',
    department_code: 'IM'
  }
]

additional_doctors_data.each do |attrs|
  doctor = User.find_or_initialize_by(email: attrs[:email])
  doctor.assign_attributes(
    first_name: attrs[:first_name],
    last_name: attrs[:last_name],
    password: 'Admin@123456',
    password_confirmation: 'Admin@123456',
    status: :active,
    clinic: clinic,
    gender: attrs[:gender],
    phone: attrs[:phone]
  )
  doctor.save!
  doctor.add_role(:doctor) unless doctor.has_role?(:doctor)

  dept = clinic.departments.find_by(code: attrs[:department_code]) || clinic.departments.first

  profile = DoctorProfile.find_or_initialize_by(user: doctor)
  profile.assign_attributes(
    clinic: clinic,
    department: dept,
    specialization: attrs[:specialization],
    license_number: attrs[:license_number],
    years_of_experience: attrs[:years_of_experience],
    consultation_fee: attrs[:consultation_fee],
    bio: attrs[:bio],
    status: :active
  )
  profile.save!

  puts "   ✓ Additional doctor created: #{doctor.email} (#{attrs[:specialization]})"
end

puts ''
puts '🩺 Additional doctors for search testing:'
[
  'neurology@mediflow.com',
  'gastro@mediflow.com',
  'pulmo@mediflow.com',
  'derma@mediflow.com',
  'cardio@mediflow.com',
  'pediatrics@mediflow.com',
  'ent@mediflow.com'
].each do |email|
  puts "   Doctor       : #{email}"
end


# ─── Symptom Synonyms For Search ─────────────────────
puts '→ Seeding symptom synonyms...'

symptom_synonyms_data = {
  'Internal Medicine' => [
    'nội khoa', 'sốt', 'sốt cao', 'cảm', 'cảm cúm', 'mệt', 'mệt mỏi',
    'đau nhức', 'u oải', 'choáng váng'
  ],
  'Cardiology' => [
    'tim mạch', 'đau ngực', 'tức ngực', 'hồi hộp', 'huyết áp', 'cao huyết áp'
  ],
  'Neurology' => [
    'thần kinh', 'đau đầu', 'chóng mặt', 'mất ngủ', 'tê tay chân', 'run tay'
  ],
  'Gastroenterology' => [
    'tiêu hóa', 'đau bụng', 'tiêu chảy', 'táo bón', 'buồn nôn', 'nôn',
    'nôn mửa', 'ói', 'dạ dày', 'trào ngược', 'khó tiêu', 'đầy bụng'
  ],
  'Pulmonology' => [
    'hô hấp', 'ho', 'khó thở', 'ho khan', 'ho có đờm', 'viêm phổi'
  ],
  'Endocrinology' => [
    'nội tiết', 'tiểu đường', 'đường huyết', 'tuyến giáp'
  ],
  'Rheumatology' => [
    'cơ xương khớp', 'đau lưng', 'đau khớp', 'viêm khớp', 'vai gáy'
  ],
  'Ophthalmology' => [
    'mắt', 'nhìn mờ', 'mờ mắt', 'thị lực', 'đau mắt'
  ],
  'ENT' => [
    'tai mũi họng', 'viêm họng', 'sổ mũi', 'nghẹt mũi', 'đau tai'
  ],
  'Dermatology' => [
    'da liễu', 'mụn', 'dị ứng', 'ngứa', 'nấm da', 'nổi mẩn đỏ'
  ],
  'Dentistry' => [
    'răng', 'đau răng', 'sâu răng', 'viêm lợi', 'chảy máu chân răng'
  ],
  'Psychiatry' => [
    'tâm thần', 'lo âu', 'trầm cảm', 'căng thẳng', 'panic'
  ],
  'Pediatrics' => [
    'nhi khoa', 'trẻ em', 'em bé', 'bé', 'trẻ sốt', 'bé nôn', 'sơ sinh'
  ],
  'Gynecology' => [
    'phụ khoa', 'kinh nguyệt', 'rối loạn kinh nguyệt', 'huyết trắng'
  ],
  'Obstetrics' => [
    'sản khoa', 'mang thai', 'thai kỳ', 'bầu', 'có thai'
  ]
}

symptom_synonyms_data.each do |specialty, keywords|
  keywords.each do |keyword|
    SymptomSynonym.find_or_initialize_by(
      normalized_keyword: Search::NormalizeQuery.call(keyword),
      specialty: specialty
    ).tap do |record|
      record.keyword = keyword
      record.weight = keyword.split.size >= 2 ? 15 : 10
      record.active = true
      record.save!
    end
  end
end

puts "   ✓ #{SymptomSynonym.count} symptom synonyms seeded"