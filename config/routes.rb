Rails.application.routes.draw do
  root to: "pages#home"

  get "/up/", to: "up#index", as: :up
  get "/up/databases", to: "up#databases", as: :up_databases

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :restaurants, only: %i[index show create update destroy] do
        resources :menus, only: %i[index show create update destroy] do
          resources :menu_items, only: %i[create destroy]
        end
      end
      resources :imports, only: %i[create]
    end
  end
end
