Rails.app.routes.draw do
  controller :bluetooth do
    get :bluetooth
    get 'bluetooth/config' => :config
    get 'bluetooth/name' => :name
    get 'bluetooth/example' => :example
    get 'bluetooth/menus' => :menus
  end
  namespace :print, defaults: { business: 'print' } do
    controller :home do
      post :message
      post :ready
      post :exception
      post :complete
      post :subscribe
      post :unsubscribe
      post :authorized
      post :offline
      post :acl
    end
    resources :mqtt_printers, only: [:show] do
      member do
        post :test_print
      end
    end

    namespace :api, defaults: { namespace: 'api' } do
      resources :printers, only: [] do
        resources :tasks, only: [:create] do
          collection do
            post :template
            post :image
          end
        end
      end
    end

    namespace :panel, defaults: { namespace: 'panel' } do
      root 'home#index'
      resources :mqtt_apps
      resources :mqtt_users do
        collection do
          get :ip
          post :new_ip
        end
        member do
          post :edit_ip
        end
        resources :mqtt_acls
      end
      resources :mqtt_printers do
        collection do
          post :search_organs
        end
        member do
          post :organ
          post :dev_type
          post :step
          post :ping
        end
        resources :tasks do
          collection do
            delete :clear
          end
          member do
            post :resend
          end
        end
      end
      resources :printers, only: [] do
        resources :printer_aims
      end
      resources :templates do
        resources :template_items do
          member do
            patch :reorder
          end
        end
        resources :template_lines
        resources :template_tables
        resources :template_defaults
        resources :template_tasks
      end
      resources :tasks, only: [] do
        collection do
          get :recent
          get :todo
        end
      end
    end

    namespace :admin, defaults: { namespace: 'admin' } do
      root 'home#index'
      controller :home do
        get :bind
        post :scan
        post :replace
        post :inner
        post :task
      end
      resource :organ
      resources :templates do
        resources :template_tasks
        resources :template_items do
          member do
            patch :reorder
          end
        end
        resources :template_lines
        resources :template_tables
        resources :template_defaults
      end
      resources :printers, only: [] do
        resources :tasks
        resources :image_tasks, only: [:new, :create]
      end
      resources :mqtt_printers do
        collection do
          get 'bind/:dev_imei' => :bind
          post :scan
        end
        member do
          post :dev_type
          post :test_print
          post :step
        end
        resources :templates, controller: 'printer/templates' do
          resources :template_tasks, controller: 'printer/template_tasks'
        end
      end
      resources :bluetooth_printers do
        collection do
          post :scan
        end
        member do
          post :dev_type
        end
      end
    end
  end
end
