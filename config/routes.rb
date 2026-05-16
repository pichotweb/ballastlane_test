# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "auth/register", to: "auth#register"
      post "auth/login",    to: "auth#login"
      delete "auth/logout", to: "auth#logout"

      get "dashboard", to: "dashboard#show"

      resources :books, only: %i[index show create update destroy]
      resources :borrowings, only: %i[index show create] do
        member do
          patch :return
        end
      end
    end
  end
end
