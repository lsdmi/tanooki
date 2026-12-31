# frozen_string_literal: true

Rails.application.routes.draw do
  use_doorkeeper do
    skip_controllers :applications, :authorized_applications, :token_info
    controllers authorizations: 'oauth/authorizations', tokens: 'oauth/tokens'
  end
  post '/oauth/register', to: 'oauth/registrations#create'
  scope format: false do
    get '/.well-known/oauth-protected-resource', to: 'oauth/metadata#protected_resource'
    get '/.well-known/oauth-protected-resource/mcp', to: 'oauth/metadata#protected_resource'
    get '/.well-known/oauth-authorization-server', to: 'oauth/metadata#authorization_server'
  end
  get 'manifest' => 'rails/pwa#manifest', defaults: { format: :json }, as: :pwa_manifest
  get 'service-worker' => 'rails/pwa#service_worker', defaults: { format: :js }, as: :pwa_service_worker

  root 'home#index'
  post '/' => 'home#index'
  get '/sitemap.xml', to: 'sitemaps#show', defaults: { format: :xml }
  post '/csp-violation-report', to: 'csp_violation_reports#create'

  devise_for :users,
             skip: %i[registrations],
             path: '',
             path_names: { sign_in: 'login' },
             controllers: {
               confirmations: 'users/confirmations',
               omniauth_callbacks: 'users/omniauth_callbacks',
               passwords: 'users/passwords',
               sessions: 'users/sessions'
             }

  devise_scope :user do
    get '/register', to: 'users/registrations#new'
    post '/register', to: 'users/registrations#create'
  end

  # Legacy routes
  get '/session/new', to: redirect('/login')
  get '/register/new', to: redirect('/register')

  authenticate :user, ->(user) { user.admin? } do
    mount MissionControl::Jobs::Engine, at: '/admin/jobs'
  end

  namespace :admin do
    resources :avatars, except: %i[new edit show update]
    resources :genres, except: %i[new show]
    resources :tags, except: %i[new show]
    resources :fiction_tags, only: %i[index create update destroy] do
      resource :merge, only: %i[new create], controller: 'fiction_tag_merges'
    end
    resources :api_limits, only: :index
    resources :api_rollbacks, only: %i[index create]
    resources :feature_requests, only: %i[index update]
    resources :audiobooks, only: :index do
      collection do
        post :inbox
        post :upload
        post :decline
        post :fulfill
      end
    end
    resources :buymeacoffee_events, only: %i[index update]
    resources :users, only: [:show]
    resources :site_announcements, except: %i[show]
    resource :showcase, only: %i[show update]
    resources :fiction_duplicates, only: :index do
      collection do
        post :merge
        post :dismiss
      end
    end
    resources :scanlator_duplicates, only: :index do
      collection do
        post :merge
        post :dismiss
      end
    end
    resources :contests do
      member do
        post :publish
        post :cancel
        post :publish_results
        post :duplicate
      end
      collection do
        get :new_from_preset
        post :create_from_preset
        get :user_options
      end
      resources :entries, only: %i[index update], module: :contests
      resources :awards, only: %i[create update], module: :contests
    end
  end

  post '/mcp', to: 'mcp#create'
  get '/mcp', to: 'mcp#show'
  delete '/mcp', to: 'mcp#destroy'

  namespace :api do
    namespace :v1 do
      get 'openapi', to: 'openapi#show', defaults: { format: :json }
      resources :chapter_images, only: :create
      resources :fictions, only: :index do
        resources :chapters, only: %i[index create], controller: 'fiction_chapters' do
          collection do
            get :batch
            get 'by_number/:number', action: :by_number, as: :by_number
          end
        end
      end
      resource :me, only: :show, controller: 'me' do
        get :fictions, to: 'mine_fictions#index'
      end
      resources :chapters, only: %i[show update] do
        member do
          post :paragraph_edits
        end
        resources :revisions, only: :index, controller: 'chapter_revisions' do
          member do
            get :diff
            post :revert
          end
        end
      end
    end
  end

  resources :contests, only: %i[show], param: :slug do
    member do
      get :comments
    end
    resource :participation, only: %i[new create destroy], module: :contests
  end

  resources :comments, except: %i[index show] do
    member do
      get :cancel_edit
      get :cancel_reply
    end
    resource :review, only: %i[create destroy], controller: 'comment_reviews'
  end
  resources :chapters, except: %i[index destroy] do
    member do
      post :record_progress
      get :comments
      get :chapter_list
      get :audio, to: 'chapter_audios#show'
    end
    resources :revisions, only: [], module: :chapters do
      member do
        post :revert
      end
    end
    resource :read, only: %i[create destroy], module: :chapters
    resources :thanks, only: :create, controller: 'chapter_thanks'
    resources :paragraph_reports, only: :create, controller: 'chapter_paragraph_reports'
  end
  resources :chapter_images, only: :create
  resources :chapter_markdown_imports, only: :create, controller: 'chapters/markdown_imports'
  resource :guest_reading_merge, only: :create
  resources :fictions, only: [] do
    collection do
      get :alphabetical, to: 'fiction_lists#alphabetical'
      get :calendar, to: 'chapters_calendar#index'
      post 'showcase/next', to: 'fictions#showcase_next', as: :next_fiction_showcase
      post 'showcase/prev', to: 'fictions#showcase_prev', as: :prev_fiction_showcase
      post 'showcase/goto', to: 'fictions#showcase_goto', as: :goto_fiction_showcase
    end
  end
  resources :fictions, only: [] do
    collection do
      scope :genres do
        get ':slug', to: 'fictions/genres#show', as: :fiction_genre
      end
    end
  end
  resources :fictions, only: [] do
    member do
      get :comments
      get :details
      get :chapter_section
      get :chapter_jump
      get :sidebar_stats
      get :similar_fictions
      post :toggle_order
      post :chapter_filter
      post :chapter_team
    end
  end
  resources :fictions do
    collection do
      get :lookup
    end
    resources :fiction_ratings, only: %i[create update]
    resources :covers, only: %i[create update destroy], module: :fictions do
      post :promote, on: :member
    end
    resources :glossary_entries, only: %i[index create update destroy], module: :fictions, path: 'glossary'
    resource :listing_nudge, only: [], module: :catalog, controller: 'listing_nudges' do
      post :complete
      post :reopen
      post :raise_expected
      post :clear_expected
      post :mark_sixteen
      post :mark_eighteen
      post :dismiss
    end
  end

  resources :fictions, only: [] do
    resource :reading_progress, only: [], controller: 'reading_progresses' do
      patch :update_status
    end
    resource :read_through, only: %i[create destroy], module: :fictions, path: 'reads/through'
  end
  resources :publications, except: %i[index show]
  resources :scanlators do
    collection do
      get :member_options
      get :lookup
    end
  end
  resources :bookshelves, param: :sqid do
    collection do
      get :fiction_options
    end
  end
  get 'search/suggestions', to: 'search/suggestions#index', as: :search_suggestions
  get 'search', to: redirect(status: 301) { |_params, request|
    terms = Array(request.params[:search]).filter_map { |t| t.to_s.strip.presence }.join(' ')
    terms.present? ? "/fictions/alphabetical?q=#{CGI.escape(terms)}" : '/fictions/alphabetical'
  }
  resources :api_tokens, only: %i[create destroy]
  resources :oauth_connections, only: :destroy
  resources :studio, only: :index do
    member do
      get :tab
    end
  end
  # Section URLs (/studio/works). Slugs must match Studio::TabCatalog::SECTION_TABS.
  get 'studio/:section', to: 'studio#index', as: :studio_section,
                         constraints: {
                           section: /works|posts|shelves|exports|teams|inbox|profile|shop|settings|access|pokemons/
                         }
  namespace :studio do
    resources :paragraph_reports, only: :update
    patch 'ai_assist', to: 'ai_assists#update', as: :ai_assist
  end
  resource :notification_badge, only: :show
  # Row actions of the /library cards: read a fiction's new chapters, follow or mute a fiction.
  resources :notifications, only: [] do
    collection { post :read_all }
    member { patch :read }
  end
  resources :notification_mutes, only: %i[create destroy]
  resource :notification_settings, only: :update
  resource :telegram_link, only: %i[create destroy]
  post 'telegram/webhook', to: 'telegram_webhooks#create', as: :telegram_webhook
  namespace :webhooks do
    post 'buymeacoffee', to: 'buymeacoffee#create', as: :buymeacoffee
  end
  get 'audio', to: 'audiobooks#show', as: :audio
  post 'audio/requests', to: 'audiobook_requests#create', as: :audio_requests
  post 'audio/unlocks', to: 'audiobook_unlocks#create', as: :audio_unlocks
  post 'ads_free', to: 'ads_free/passes#create', as: :ads_free_pass
  resources :feature_requests, only: %i[index create]
  resources :tales, only: %i[index show]
  resources :users, only: :update
  resource :content_filter, only: :update, controller: 'users/content_filters'

  resources :profiles, only: :show, param: :id, path: 'profile' do
    member do
      get :pokemon_stats
      post :pokemon_challenge, to: 'pokemon_challenges#create'
    end
  end

  resources :youtube_videos, path: 'watch', only: %i[index show] do
    collection do
      post :index
    end
  end

  # Chat routes
  get '/chat/recent_messages', to: 'chat#recent_messages'
  post '/adult_content_acknowledge', to: 'adult_content_acknowledgements#create', as: :adult_content_acknowledge

  # Redirect old routes to new studio controller with appropriate tabs
  get :blogs, to: 'studio#set_tab_and_redirect', defaults: { tab: 'blogs' }
  get :pokemons, to: 'studio#set_tab_and_redirect', defaults: { tab: 'pokemons' }
  get :avatars, to: 'studio#set_tab_and_redirect', defaults: { tab: 'profile' }
  get :readings, to: 'studio#set_tab_and_redirect', defaults: { tab: 'writings' }
  get :scanlators, to: 'studio#set_tab_and_redirect', defaults: { tab: 'teams' }
  get :notifications, to: 'studio#set_tab_and_redirect', defaults: { tab: 'notifications' }
  get :epub_exports, to: 'studio#set_tab_and_redirect', defaults: { tab: 'epub_exports' }

  post :blogs, to: 'studio#set_tab_and_redirect', defaults: { tab: 'blogs' }
  post :pokemons, to: 'studio#set_tab_and_redirect', defaults: { tab: 'pokemons' }
  post :avatars, to: 'studio#set_tab_and_redirect', defaults: { tab: 'profile' }
  post :readings, to: 'studio#set_tab_and_redirect', defaults: { tab: 'writings' }
  post :scanlators, to: 'studio#set_tab_and_redirect', defaults: { tab: 'teams' }
  post :notifications, to: 'studio#set_tab_and_redirect', defaults: { tab: 'notifications' }
  post :epub_exports, to: 'studio#set_tab_and_redirect', defaults: { tab: 'epub_exports' }

  # Redirect scanlators index to studio teams tab
  get 'scanlators/index', to: 'studio#set_tab_and_redirect', defaults: { tab: 'teams' }
  get 'downloads/epub_exports', to: 'studio#set_tab_and_redirect', defaults: { tab: 'epub_exports' }

  resources :readings, only: %i[show destroy]

  post :pokemon_details, to: 'users#pokemon_details', as: :pokemon_details

  get :library, to: 'library#index'
  patch 'reading_progresses/:id', to: 'library#update_status', as: :update_reading_progress

  get :about, to: 'pages#about'
  get '/developers', to: 'pages#api', as: :api_docs
  get :friends, to: 'pages#friends'
  get :rules, to: 'pages#rules'
  get :privacy, to: 'pages#privacy'
  get '/privacy-policy', to: redirect('/privacy', status: 301)

  get '/awards/:year', to: 'annual_awards#show', as: :annual_awards, constraints: { year: /\d{4}/ }

  get '/pokemon/wild', to: 'wild_encounters#show', as: :wild_encounter
  get '/pokemon/dex', to: redirect('/studio/pokemons')
  get '/pokemon/leaderboard', to: 'pokemon_leaderboard#show', as: :pokemon_leaderboard
  get '/pokemon/history', to: 'pokemon_history#show', as: :pokemon_history
  get '/pokemon/bag', to: 'pokemon_bag#show', as: :pokemon_bag
  get '/pokemon/shop', to: 'pokemon_shop#show', as: :pokemon_shop
  post '/pokemon/shop', to: 'pokemon_shop#create'
  get '/pokemon/top_trainers', to: 'pokemon_top_trainers#show', as: :pokemon_top_trainers
  post '/pokemon/catch', to: 'user_pokemons#create', as: :catch_pokemon
  post '/pokemon/training', to: 'user_pokemons#training', as: :training_pokemon
  patch '/pokemon/teams', to: 'pokemon_teams#update', as: :pokemon_teams

  post '/pokemon/opponent/regenerate', to: 'user_pokemons#regenerate_opponent', as: :regenerate_pokemon_opponent
  post '/pokemon/items', to: 'pokemon_items#create', as: :pokemon_items
  post '/pokemon/releases', to: 'pokemon_releases#create', as: :pokemon_releases

  post :battle_start, to: 'pokemon_battles#start', as: :battle_start
  get '/pokemon/battles/:id/og.png', to: 'pokemon_battles#og', as: :pokemon_battle_og, defaults: { format: :png }
  get '/pokemon/battles/:id', to: 'pokemon_battles#show', as: :pokemon_battle
  post '/pokemon/raid_attacks', to: 'pokemon_raid_attacks#create', as: :pokemon_raid_attacks

  resources :downloads, only: [] do
    member { get :epub }
  end
  resources :downloads, only: [] do
    collection { get :epub_multiple }
  end
  resources :downloads, only: [] do
    collection { get 'fictions/:fiction_id/epub', to: 'downloads#epub_fiction', as: :epub_fiction }
  end
  resources :downloads, only: [] do
    collection do
      get 'epub_exports/:token/status', to: 'downloads#epub_export_status', as: :epub_export_status
      get 'epub_exports/:token/file', to: 'downloads#epub_export_file', as: :epub_export_file
    end
  end

  if Rails.env.development?
    require 'lookbook'

    mount Lookbook::Engine, at: '/lookbook'
  end
end
