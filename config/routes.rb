Rails.application.routes.draw do
  # SAML設定管理
  resources :service_providers
  get "idp_info", to: "idp_info#index"
  get "idp_info/certificate", to: "idp_info#download_certificate", as: "download_certificate"

  # SAML IdP endpoints
  get "saml/metadata", to: "saml#metadata"
  get "saml/auth", to: "saml#create"
  post "saml/auth", to: "saml#create"

  # User registration
  get "users/sign_up", to: "users#new", as: "sign_up"
  post "users/sign_up", to: "users#create"

  # Session management
  get "users/sign_in", to: "sessions#new", as: "sign_in"
  post "users/sign_in", to: "sessions#create"
  delete "users/sign_out", to: "sessions#destroy", as: "sign_out"

  # Home
  root "home#index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
