# frozen_string_literal: true

Rails.application.routes.draw do
  get '/health', to: proc { [200, {}, [{ status: 'ok' }.to_json]] }

  mount ActionCable.server => '/cable'

  # ✅ devise_for phải đặt NGOÀI namespace
  devise_for :users,
             path:       'api/v1/auth',
             path_names: {
               sign_in:      'sign_in',
               sign_out:     'sign_out',
               registration: 'sign_up',
               password:     'password'
             },
             controllers: {
               sessions:      'api/v1/auth/sessions',
               registrations: 'api/v1/auth/registrations',
               passwords:     'api/v1/auth/passwords',
               omniauth_callbacks:   'api/v1/auth/omniauth_callbacks'
             }

  namespace :api do
    namespace :v1 do
      post 'auth/refresh', to: 'auth/tokens#refresh'
      post   'auth/2fa/generate', to: 'auth/two_factors#generate'
      post   'auth/2fa/verify',   to: 'auth/two_factors#verify'
      delete 'auth/2fa/disable',  to: 'auth/two_factors#disable'

      resource :profile, only: [] do
        get   :me
        patch :update
        patch :change_password
      end

      resources :users, only: %i[index show update destroy] do
        member do
          post   :assign_role
          delete :remove_role
        end
      end

      resources :clinics do
        resources :departments
      end

    end
  end
end