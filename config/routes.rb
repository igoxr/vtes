Rails.application.routes.draw do
  resource :session
  resource :registration, only: %i[ new create ]
  resources :confirmations, only: %i[ new create show ], param: :token
  resource :account, only: :show
  get "account/avatar/:size", to: "account_avatars#show", as: :account_avatar, constraints: { size: /sidebar|menu/ }
  resource :style_profile, only: :show
  resources :passwords, param: :token
  resources :cards, only: %i[ index show ]
  resources :precons, only: %i[ index show ]
  resources :twda_decks, path: "twda", only: %i[ index show ] do
    resource :copy, only: %i[ new create ], controller: "twda_deck_copies"
    resource :strategy, only: %i[ update destroy ], controller: "twda_deck_strategies" do
      post :classify
    end
  end
  resources :decks, only: %i[ index new create show edit update destroy ] do
    resources :cards, only: %i[ update destroy ], controller: "deck_cards"
    resource :export, only: :show, controller: "deck_exports"
    resource :validation, only: :create, controller: "deck_validations"
    resource :comparison, only: :show, controller: "deck_comparisons"
    resource :simulation, only: :show, controller: "deck_simulations"
    resource :suggestions, only: %i[ show update ], controller: "deck_suggestions"
    resource :import, only: %i[ new create ], controller: "deck_imports" do
      post :confirm
    end
    resource :strategy, only: %i[ update destroy ], controller: "deck_strategies" do
      post :classify
    end
  end
  resources :deck_cards, only: :create
  resource :collection, only: :show do
    resources :items, only: %i[create edit update destroy], controller: "collection_items" do
      resource :quantity, only: :update, controller: "collection_item_quantities"
    end
    resource :export, only: :show, controller: "collection_exports"
    resource :import, only: %i[new create show destroy], controller: "collection_imports" do
      post :confirm
    end
  end
  namespace :admin do
    resources :twda_imports, only: %i[ index create ]
    resources :knowledge, only: %i[ index create ]
    resources :strategies, only: %i[ index new create edit update ]
    resource :strategy_settings, only: %i[ edit update ]
    resources :combo_signatures, only: %i[ new create edit update ]
    resources :llm_providers, except: :show
    resources :llm_models, only: %i[ new create edit update ]
  end
  get "assistant", to: "assistant_conversations#index"
  scope :assistant do
    resource :credential, only: %i[ show create update destroy ], controller: "assistant_credentials", as: :assistant_credential
    resources :conversations, only: %i[ show destroy ], controller: "assistant_conversations", as: :assistant_conversations
    resources :questions, only: :create, controller: "assistant_questions", as: :assistant_questions do
      resource :application, only: :create, controller: "assistant_applications"
    end
  end
  get "changelog", to: "changelogs#show"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#show"
end
