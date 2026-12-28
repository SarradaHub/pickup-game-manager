Rails.application.routes.draw do
  # API routes under /api/v1 namespace
  namespace :api do
    namespace :v1 do
      resources :payments, defaults: { format: :json }
      resources :matches, defaults: { format: :json }
      resources :athletes, defaults: { format: :json }
      resources :expenses, defaults: { format: :json }
      resources :incomes, defaults: { format: :json }
    end
  end

  resource :session, path: "entrar", only: %i(new create destroy), path_names: { new: "" } do
    resource :password_reset, path: "esqueci", only: %i(new create), path_names: { new: "" }
    resource :callback, path: "retorno", only: %i(show create), controller: "session_callbacks"
    resource :password, path: "senha", only: %i(edit update), path_names: { edit: "" }
    resources :social_sign_ins, path: "social", param: :provider, only: :show,
                                constraints: { provider: Regexp.union(SupabaseAuth::PROVIDERS.keys) }
  end

  # Legacy routes (keep for backward compatibility)
  resources :payments do
    patch :pay, on: :member
  end
  resources :matches do
    patch :attendance, on: :member
  end
  resources :athletes
  resources :expenses
  resources :incomes
  get "dashboard", to: "dashboard#index"
  get "jogos", to: "matches#index", as: :jogos
  get "financeiro.csv", to: "finance_exports#show", as: :finance_export
  get "atletas", to: "athletes#index", as: :atletas
  get "pagamentos", to: "payments#index", as: :pagamentos
  get "receitas", to: "incomes#index", as: :receitas
  get "despesas", to: "expenses#index", as: :despesas
  get "devedores", to: "debtors#index", as: :devedores
  patch "devedores/:id/quitar", to: "debtors#settle", as: :settle_debtor
  get "planejamento", to: "financial_plannings#show", as: :planejamento
  scope "planejamento" do
    resource :financial_setting, path: "configuracao", only: %i(edit update)
    resources :friendly_incomes, path: "amistosos", only: %i(create)
    resources :planned_events, path: "eventos", except: %i(index) do
      resources :planned_event_costs, path: "custos", only: %i(create update destroy)
    end
  end
  post "dashboard/calculate_equilibrium", to: "dashboard#calculate_equilibrium"

  get "up" => "rails/health#show", as: :rails_health_check

  # Standardized health check endpoints for microservices
  get "health", to: "health#health"
  get "ready", to: "health#ready"

  root "dashboard#index"
end
