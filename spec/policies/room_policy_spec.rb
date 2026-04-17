# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RoomPolicy, type: :policy do
  let(:clinic)      { create(:clinic) }
  let(:admin)       { create(:user, clinic:).tap { |u| u.add_role(:admin) } }
  let(:super_admin) { create(:user).tap { |u| u.add_role(:super_admin) } }
  let(:doctor)      { create(:user, clinic:).tap { |u| u.add_role(:doctor) } }
  let(:patient)     { create(:user).tap { |u| u.add_role(:patient) } }
  let(:room)        { create(:room, clinic:) }

  subject { described_class }

  describe '#index? / #show?' do
    %i[admin doctor patient].each do |role_user|
      it "allows #{role_user}" do
        user = send(role_user)
        expect(subject.new(user, room).index?).to be true
        expect(subject.new(user, room).show?).to  be true
      end
    end
  end

  describe '#create? / #update? / #destroy?' do
    it 'allows admin' do
      expect(subject.new(admin, room).create?).to  be true
      expect(subject.new(admin, room).update?).to  be true
      expect(subject.new(admin, room).destroy?).to be true
    end

    it 'allows super_admin' do
      expect(subject.new(super_admin, room).create?).to be true
    end

    it 'denies doctor' do
      expect(subject.new(doctor, room).create?).to  be false
      expect(subject.new(doctor, room).update?).to  be false
      expect(subject.new(doctor, room).destroy?).to be false
    end

    it 'denies patient' do
      expect(subject.new(patient, room).create?).to be false
    end
  end
end