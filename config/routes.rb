Rails.application.routes.draw do
  root "pages#home"
  devise_for :users, controllers: {
    sessions: "users/sessions",
    registrations: "users/registrations"
  }

  # user_path
  resources :users, only: [:show] # Defines /users/:id

  # user_contacts_path
  resources :users, only: [] do
    resource :avatar, only: [:destroy], module: :users     
    resources :contacts, only: [:index, :create, :destroy]
  end

  # group_path
  resources :groups # Defines /groups/:id

  # group_messages_path
  resources :groups, only: [] do
    resource :avatar, only: [:destroy], module: :groups
    resources :messages
    
    member do
      get :add_users
      patch :update_users
      get :remove_users
      delete :destroy_users
    end
  end
 
  # room_messages_path
  resources :rooms do
    resources :messages
  end

  resources :messages, only: [:destroy]

  get 'search', to: 'search#find_all'

  # UNREAD NOTIFICATIONS
  get 'users/:id/unread_notifications', to: "users#check_unread_notifications"
  get 'groups/:id/unread_notifications', to: "groups#check_unread_notifications"

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"
end
