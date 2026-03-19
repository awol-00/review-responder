Rails.application.routes.draw do
  # Setup flow
  root "dealers#new"
  resources :dealers, only: [ :create ]

  # Google OAuth
  get "auth/google", to: "oauth_callbacks#redirect", as: :google_auth
  get "auth/google/callback", to: "oauth_callbacks#callback", as: :google_callback

  # Review approval/edit (token-based, no login required)
  get "reviews/:token/approve", to: "reviews#approve", as: :approve_review
  get "reviews/:token/edit", to: "reviews#edit", as: :edit_review
  patch "reviews/:token", to: "reviews#update", as: :update_review

  # Success page
  get "success", to: "pages#success"

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
