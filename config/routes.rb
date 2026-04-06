Rails.application.routes.draw do
  devise_for :users,
             defaults: { format: :json },
             controllers: {
               sessions: "users/sessions",
               registrations: "users/registrations"
             }

  namespace :api do
    resources :books
    resources :borrows, only: [:index, :show, :create, :destroy] do
      member do
        post :return
      end
    end
    get "dashboard", to: "dashboard#index"
  end
end
