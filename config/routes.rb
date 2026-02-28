Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "import", to: "imports#create"

      resources :documents, only: [:index, :show, :destroy] do
        resources :sentences, only: [:index]
      end

      resources :alignments, only: [:index, :show, :destroy] do
        member do
          get :stats
          get :export
        end
        resources :aligned_pairs, only: [:index] do
          collection do
            get :search
          end
        end
      end

      resources :aligned_pairs, only: [:show, :update, :destroy] do
        member do
          post :merge_with_next
        end
      end

      get "search", to: "search#index"
    end
  end
end
