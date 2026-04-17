# spec/factories/doctor_ratings.rb
FactoryBot.define do
  factory :doctor_rating do
    association :appointment
    rating  { rand(1..5) }
    comment { 'Bác sĩ rất nhiệt tình và chuyên nghiệp.' }
    status  { :published }

    after(:build) do |rating|
      rating.doctor_profile ||= rating.appointment.doctor_profile
      rating.patient        ||= rating.appointment.patient
    end
  end
end