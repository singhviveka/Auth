# app/operations/signup/create_user_and_org.rb
require 'dry/transaction'
require 'dry/monads'

module Signup
  class CreateUserAndOrg
    include Dry::Transaction

    step :validate_params
    step :create_db_records
    step :create_stytch_user
    step :persist_stytch_id

    private

    def validate_params(input)
      org = input.dig(:org) || {}
      user = input.dig(:user) || {}
      return Failure("org name required") unless org[:name].present?
      return Failure("user email required") unless user[:email].present?
      Success(input)
    end

    def create_db_records(input)
      ActiveRecord::Base.transaction do
        org = Organization.create!(name: input[:org][:name])
        user = User.create!(email: input[:user][:email].downcase.strip, name: input[:user][:name])
        Membership.create!(user: user, organization: org, role: input[:user][:role] || 'admin')
        # Return ActiveRecord objects in input for later steps
        input.merge!(org: org, user: user)
      end
      Success(input)
    rescue => e
      Failure("db error: #{e.message}")
    end

    def create_stytch_user(input)
      user = input[:user]
      begin
        stytch_resp = StytchService.create_user(email: user.email, name: user.name)
        Success(input.merge(stytch_resp: stytch_resp))
      rescue => e
        # On failure to create remote user, rollback DB created records
        ActiveRecord::Base.transaction do
          # Remove created membership/user/org to keep consistent
          input[:user].destroy rescue nil
          input[:org].destroy rescue nil
        end
        Failure("stytch create error: #{e.message}")
      end
    end

    def persist_stytch_id(input)
      if input[:stytch_resp] && input[:stytch_resp]['user_id']
        input[:user].update!(stytch_user_id: input[:stytch_resp]['user_id'])
        Success(input[:user])
      else
        Failure("invalid stytch response")
      end
    end
  end
end
