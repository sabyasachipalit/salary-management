Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      resources :employees

      get "salary_insights", to: "salary_insights#show"
      get "reference_data/countries", to: "reference_data#countries"
    end
  end
end
