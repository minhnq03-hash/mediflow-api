# frozen_string_literal: true

module Api
  module V1
    class DoctorRatingsController < BaseController
      before_action :set_doctor_profile

      def index
        ratings = @doctor_profile.doctor_ratings
                                  .published
                                  .includes(:patient)
                                  .ordered

        render_success(
          data: DoctorRatingSerializer.render_as_hash(ratings),
          meta: {
            average_rating: @doctor_profile.average_rating,
            total_ratings:  @doctor_profile.total_ratings
          }
        )
      end

      def create
        authorize DoctorRating
        result = Doctors::CreateRatingService.call(
          patient:        current_user,
          appointment_id: params[:appointment_id],
          rating:         params[:rating],
          comment:        params[:comment]
        )

        result.success? ? render_success(data: DoctorRatingSerializer.render_as_hash(result.data), status: :created)
                        : render_error(errors: result.errors)
      end

      private

      def set_doctor_profile
        @doctor_profile = DoctorProfile.find(params[:doctor_profile_id])
      end
    end
  end
end