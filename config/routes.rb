# frozen_string_literal: true

Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  # ✅ devise_for NGOÀI namespace - Warden mới nhận ra sign_in path
  devise_for :users,
             path:        'api/v1/auth',
             path_names:  {
               sign_in:      'sign_in',
               sign_out:     'sign_out',
               registration: 'sign_up',
               password:     'password'
             },
             controllers: {
               sessions:      'api/v1/auth/sessions',
               registrations: 'api/v1/auth/registrations',
               passwords:     'api/v1/auth/passwords'
             }

  namespace :api do
    namespace :v1 do
      namespace :auth do
        get  'oauth/:provider',     to: 'omniauth_callbacks#create'
        post '2fa/generate',        to: 'two_factors#generate'
        post '2fa/verify',          to: 'two_factors#verify'
        post '2fa/disable',         to: 'two_factors#disable'
        post 'refresh',             to: 'tokens#refresh'
        post 'invitation',          to: 'invitations#create'
        get  'invitation/validate', to: 'invitations#validate'
        post 'invitation/accept',   to: 'invitations#accept'
      end

      get   'profile/me',              to: 'profile#me'
      get   'profile/login_history',   to: 'profile#login_history'
      patch 'profile/update',          to: 'profile#update'
      patch 'profile/change_password', to: 'profile#change_password'

      get 'search/analytics', to: 'search_analytics#index'

      resources :users, only: %i[index show update destroy] do
        member do
          post   :assign_role
          delete :remove_role
          patch  :deactivate
        end
      end

      resources :clinics do
        resources :departments
        resources :rooms
        resources :service_catalogs

        resources :working_hours,
                  controller: 'clinic_working_hours',
                  only:       %i[index] do
          collection { put :upsert }
        end

        resources :holidays,
                  controller: 'clinic_holidays',
                  only:       %i[index create update destroy]
      end

      resources :appointment_slots, only: %i[index]

      resources :appointments, only: %i[index show create] do
        collection { post :walkin }
        member do
          patch :confirm
          patch :cancel
          patch :reschedule
          patch :checkin
        end
      end

      resources :doctor_profiles, only: %i[index show create update] do
        collection do
          get :search
        end
        member { get :statistics }
        resources :schedules,
                  controller: 'doctor_schedules',
                  only:       %i[index create update destroy]

        resources :ratings,
                  controller: 'doctor_ratings',
                  only:       %i[index create]

        resources :leave_requests,
                  controller: 'leave_requests',
                  only:       %i[index create show] do
          member do
            patch :approve
            patch :reject
          end
        end
      end

      resources :notifications, only: %i[index] do
        collection { patch :mark_all_read }
        member     { patch :mark_read }
      end
    end
  end
end