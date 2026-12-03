Rails.application.routes.draw do
  # authentication and user status routes are automatically defined and are not configured here

  # public static & home routes
  root to: 'static#public_home'
  get 'public_home', to: 'static#public_home'
  get 'about', to: 'static#about'
  get 'credits', to: 'static#credits'
  get 'legal', to: 'static#legal'
  resource :session, controller: "sessions", only: [:create]
  get 'account_suspended', to: 'account_suspensions#show', as: :suspended_account
  get 'sign_in', to: 'clearance/sessions#new', as: :sign_in
  delete 'sign_out', to: 'clearance/sessions#destroy', as: :sign_out
  get 'sign_up', to: 'registrations#new'
  post 'users', to: 'registrations#create'
  resources :passwords, controller: "clearance/passwords", only: [:create, :new]
  resources :players, only: [] do
    resource :password, controller: "clearance/passwords", only: [:edit, :update]
  end
  namespace :admin do
    resources :user_suspension_events, only: [:index]
    resources :user_password_controls, only: [:index] do
      post :reset_password, on: :member
      post :temporary_password, on: :member
      post :suspend, on: :member
      post :restore, on: :member
    end
  end
  get 'play/choose', to: 'play#choose'
  post 'play/cue', to: 'play#cue'
  get 'play/play', to: 'play#play'
  get 'play/play_song', to: 'play#play_song'
  get 'play/play_all', to: 'play#play_all'
  get 'play/download', to: 'play#download'

  # Band creation is disabled during closed beta.
  # Restore :new and :create when public band signup is ready.
  # resources :bands do
  resources :bands, except: [:new, :create] do
    resource :invitation, only: [:new, :create], controller: "band_invitations"
  end
  resources :players
  resources :lists do
    post :copy, on: :member
    post :randomize, on: :member
  end
  resources :gigs, except: [ :index, :destroy ] do
    collection do
      get :past
      get :upcoming
    end

    member do
      post :rebook
      get :retrospective
      patch :retrospective, action: :update_retrospective
    end
  end
  resources :songs do
    get :sheets, on: :member
  end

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
