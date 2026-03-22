Rails.application.routes.draw do
  root 'uploads#new'
  resources :uploads, only: [:new, :create]
  get 'analytics', to: 'analytics#index'
  get 'analytics/download', to: 'analytics#download'
end