module Api
    module V1
      class MagicLinksController < ApplicationController
        # POST /api/v1/magic_link/request
        # Body: { email: "user@example.com" }
        skip_before_action :verify_authenticity_token
  
        def request_magic_link
          email = params.require(:email).downcase.strip
          user = User.find_by(email: email)
  
          if user.nil?
            # Guard 1: If user does not exist locally, try to clean up Stytch (if present) and return 404
            stytch_user = StytchService.find_user_by_email(email)
            StytchService.delete_user(stytch_user['user_id']) if stytch_user && stytch_user['user_id'].present?
            return render json: { error: 'User not found' }, status: :not_found
          end
  
          begin
            # Ask Stytch to send magic link for this user (B2B flow). The implementation below expects StytchService to
            # either map to existing Stytch user or create one; adjust per Stytch B2B API contract.
            resp = StytchService.send_magic_link_to_user(email: user.email, user_id: user.stytch_user_id)
            if resp && resp['status'] == 'ok'
              render json: { message: 'Magic link sent (if email exists)' }, status: :ok
            else
              render json: { error: 'Failed to request magic link' }, status: :bad_gateway
            end
          rescue => e
            Rails.logger.error("MagicLink error: #{e.inspect}")
            render json: { error: 'Internal error' }, status: :internal_server_error
          end
        end
      end
    end
  end
  