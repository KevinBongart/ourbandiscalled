Ourbandiscalled::Application.routes.draw do
  # Declared first: the album route below matches any single path segment.
  get "up" => "rails/health#show", as: :rails_health_check

  resources :records, only: [ :show ], path: "/"
  root "records#new"
end
