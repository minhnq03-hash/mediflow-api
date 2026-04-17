# frozen_string_literal: true

module Api
  module V1
    class DoctorProfilesController < BaseController
      before_action :set_doctor_profile, only: %i[show update statistics]

      def index
        doctors = policy_scope(DoctorProfile)
                    .includes(:user, :department)
                    .ordered
        render_success(data: DoctorProfileSerializer.render_as_hash(doctors))
      end

      def show
        authorize @doctor_profile
        render_success(data: DoctorProfileSerializer.render_as_hash(@doctor_profile))
      end

      def create
        authorize DoctorProfile
        doctor_profile = DoctorProfile.new(doctor_profile_params)
        if doctor_profile.save
          render_success(
            data:   DoctorProfileSerializer.render_as_hash(doctor_profile),
            status: :created
          )
        else
          render_error(errors: doctor_profile.errors.full_messages)
        end
      end

      def update
        authorize @doctor_profile
        if @doctor_profile.update(doctor_profile_params)
          render_success(data: DoctorProfileSerializer.render_as_hash(@doctor_profile))
        else
          render_error(errors: @doctor_profile.errors.full_messages)
        end
      end

      def statistics
        unless current_user.has_role?(:admin) ||
               current_user.has_role?(:super_admin) ||
               @doctor_profile.user_id == current_user.id
          return render_error(
            errors: ['You are not authorized'],
            status: :forbidden,
            code: 'FORBIDDEN'
          )
        end
      
        render_success(data: @doctor_profile.statistics)
      end

      def search
        doctors_scope = policy_scope(DoctorProfile)
      
        result = Doctors::SearchDoctorsService.call(
          scope: doctors_scope,
          query: params[:q],
          specialty: params[:specialty],
          min_fee: params[:min_fee],
          max_fee: params[:max_fee],
          sort_by: params[:sort_by]
        )
      
        Search::CreateSearchLogService.call(
          query: params[:q],
          normalized_query: result[:normalized_query],
          suggested_specialty: result[:suggested_specialty],
          matched_keywords: result[:matched_keywords],
          result_count: result[:total_count],
          user: current_user,
          clinic: current_user&.clinic
        )
      
        render_success(
          data: DoctorProfileSerializer.render_as_hash(result[:doctors]),
          meta: {
            suggested_specialty: result[:suggested_specialty],
            normalized_query: result[:normalized_query],
            matched_keywords: result[:matched_keywords],
            total_count: result[:total_count]
          }
        )
      end

      private

      def set_doctor_profile
        @doctor_profile = DoctorProfile.find(params[:id])
      end

      def doctor_profile_params
        params.require(:doctor_profile).permit(
          :user_id, :clinic_id, :department_id,
          :specialization, :license_number, :bio,
          :consultation_fee, :years_of_experience, :status
        )
      end
    end
  end
end