Rails.application.routes.draw do
    namespace :api do
      namespace :v1 do
        post 'signup', to: 'signups#create'            # internal/admin signup
        post 'magic_link/request', to: 'magic_links#request_magic_link' # public endpoint
      end
    end
  end
  