# app/services/stytch_service.rb
require 'httparty'

module StytchService
  extend self

  STYTCH_BASE = ENV.fetch('STYTCH_BASE_URL', 'https://api.stytch.com/v1')

  def client_auth
    {
      username: ENV.fetch('STYTCH_PROJECT_ID'),
      password: ENV.fetch('STYTCH_SECRET')
    }
  end

  # Find a user by email in Stytch (B2B-specific endpoint may vary)
  def find_user_by_email(email)
    # Example using a search endpoint (adjust to actual Stytch B2B endpoints)
    url = "#{STYTCH_BASE}/b2b/sessions" # replace with correct endpoint if needed
    # If no dedicated search endpoint, adapt to your B2B user list endpoint.
    # Here we provide a placeholder response structure for the controller to use.
    nil
  end

  # Delete user in Stytch if orphaned
  def delete_user(stytch_user_id)
    return unless stytch_user_id.present?
    url = "#{STYTCH_BASE}/b2b/users/#{stytch_user_id}"
    resp = HTTParty.delete(url, basic_auth: client_auth, headers: json_headers)
    resp.parsed_response
  end

  # Create user in Stytch (B2B create user)
  def create_user(email:, name:)
    url = "#{STYTCH_BASE}/b2b/users"
    body = { email: email, name: name }.compact
    resp = HTTParty.post(url, basic_auth: client_auth, headers: json_headers, body: body.to_json)
    handle_response(resp)
  end

  # Send magic link by user_id (or email). Adjust per Stytch docs (sessions/create or passwordless/send)
  def send_magic_link_to_user(email:, user_id: nil)
    # Example using passwordless or B2B magic link endpoint:
    url = "#{STYTCH_BASE}/passwords/email" # placeholder: replace with B2B passwordless endpoint
    body = { email: email, login_magic_link: true }
    resp = HTTParty.post(url, basic_auth: client_auth, headers: json_headers, body: body.to_json)
    handle_response(resp)
  end

  private

  def json_headers
    { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }
  end

  def handle_response(resp)
    if resp.success?
      resp.parsed_response
    else
      Rails.logger.error("Stytch API error: #{resp.code} #{resp.body}")
      raise "Stytch API error: #{resp.code}"
    end
  end
end
