Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
  get "/auth/:provider/callback", to: "sessions#create"
  get "/auth/failure", to: "sessions#failure"
  get "/api/me", to: "users#me"
  delete "/api/logout", to: "sessions#destroy"

  scope "/api" do
    resources :debts, only: [ :index, :create, :update, :destroy ]  do
      resources :contributions, only: [ :index, :create ]
      resources :balance_adjustments, only: [ :create ]
    end
    resources :contributions, only: [ :destroy ]
    resource :household, only: [ :show ]
    resources :invitations, only: [ :create ]

    resource :strategy, only: [ :show, :update ] do
      post :apply
    end
    resource :payoff, only: [ :show ]
  end
end
