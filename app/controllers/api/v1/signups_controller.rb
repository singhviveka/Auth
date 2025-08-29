module Api
    module V1
      class SignupsController < ApplicationController
        # Expect JSON: { org: { name: "Org" }, user: { email: "...", name: "..." } }
        def create
          result = Signup::CreateUserAndOrg.new.call(params.require(:payload).permit!)
          if result.success?
            render json: { status: 'ok', user: result.value! }, status: :created
          else
            render json: { error: result.failure }, status: :unprocessable_entity
          end
        end
      end
    end
  end
  