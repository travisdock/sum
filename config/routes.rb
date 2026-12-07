Rails.application.routes.draw do
  mount MissionControl::Jobs::Engine, at: '/jobs'

  namespace :api do
    resources :entries, only: [:create]
    get 'docs', to: 'docs#show'
  end

  get 'up' => 'rails/health#show', as: :rails_health_check

  # PWA routes
  get '/manifest.json', to: 'pwa#manifest'
  get '/service-worker.js', to: 'pwa#service_worker'

  resources :recurrables
  resources :tags
  resources :entries
  post '/filtered_entries', to: 'entries#index'
  get '/export/entries', to: 'entries#export'

  resources :categories do
    delete 'remove', on: :member
  end
  get '/merge_categories', to: 'categories#merge_form'
  post '/merge_categories', to: 'categories#merge'

  # Dashboard
  get '/dashboard', to: 'dashboards#show'
  post '/dashboard', to: 'dashboards#show'

  # Charts
  resource :charts, only: [:show]

  # Authentication routes
  resource :session
  resources :passwords, param: :token

  # Signup disabled to stop bot registrations. Uncomment (and the link in sessions/new) to re-enable.
  # get '/signup', to: 'users#new', as: :signup
  # post '/signup', to: 'users#create'

  resources :users, only: [:edit, :update]
  resources :api_tokens, only: %i[index new create destroy]

  # Root routes
  constraints lambda { |req| Session.find_by(id: req.cookie_jar.signed[:session_id]).present? } do
    root 'entries#new', as: :authenticated_root
  end

  root 'sessions#new'

  if Rails.configuration.database_configuration[Rails.env]['database'] == 'storage/test.sqlite3'
    get '/clear_db', to: 'test#clear_db'
  end
end
