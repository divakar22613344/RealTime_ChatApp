Rails.application.routes.draw do
  root "pages#home"
  devise_for :users

  resources :users, only: [:show]

  resources :users, only: [] do
    resource :avatar, only: [:destroy], module: :users
    resources :contacts, only: [:index, :create, :destroy]
  end

  #group_path
  resources :groups #Defines /groups/:id

  #groups_messages_path
  resources :groups, only: [] do
    resources :avatar, only: [:destroy], module: :groups
    resources :messages
  end

  #room_message_path
  resources :rooms, only: [] do
    resources :messages
  end

  resources :messages, only: [:destroy]

  get 'search', to: 'search#find_all'

  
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
