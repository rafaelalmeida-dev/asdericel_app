Rails.application.routes.draw do
  resources :vinculos
  resources :relatorios, only: [ :index ] do
    collection do
      get :associados
      get :atletas_tecnicos
      get :eventos
    end
  end
  resources :noticias
  resources :responsaveis
  resources :estados_civis
  resources :funcoes
  resources :dirigentes, only: %i[index show]
  resources :modalidades
  resources :atletas do
    member do
      get :ficha
      get :ficha_assinada
      get "anexos/:campo", action: :anexo, as: :anexo
    end
  end
  resources :calcas
  resources :camisas
  resources :associados do
    member do
      patch :inativar
      get :ficha
      get "anexos/:campo", action: :anexo, as: :anexo
    end
  end
  resources :pessoas
  resources :ensinos
  resources :categorias
  resources :equipes do
    member do
      get  :atletas
      post :associar_atletas
      delete :remover_atleta
      post :adicionar_comissao
      delete :remover_comissao
    end
  end
  resources :escolas
  resources :participacoes_eventos, path: "eventos/participacoes",
    only: %i[index show new create edit update] do
    get :anexo, on: :member
  end
  resources :eventos
  resources :federacoes
  resources :parentescos
  resources :sexos
  resources :roles
  devise_for :users, controllers: {
    sessions: "users/sessions",
    registrations: "users/registrations"
  }
  resources :users, only: %i[index edit update destroy]

  get "up" => "rails/health#show", as: :rails_health_check
  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "club-history" => "externo#club_history", as: :club_history
  get "simbolo" => "externo#simbolo", as: :simbolo
  get "galeria" => "externo#galeria", as: :galeria
  get "diretoria" => "externo#diretoria", as: :diretoria
  get "doacoes" => "externo#doacoes", as: :doacoes

  # Rotas públicas de notícias
  get "noticias-publico" => "externo#noticias", as: :noticias_publico
  get "noticia/:id" => "externo#noticia", as: :noticia_publico
  # Defines the root path route ("/")

  root "home#index"  # Página pública

  get "dashboard", to: "pages#dashboard" # Página logada
end
