# frozen_string_literal: true

require_relative '../../lib/omniauth/strategies/mastodon'
require_relative '../../lib/omniauth/strategies/bluesky'
require_relative '../../lib/bluesky/oauth_store'
require_relative '../../lib/bluesky/http_client'
require_relative '../../lib/bluesky/resolver'

AuthProto.configure do |config|
  config.http_client = Bluesky::HttpClient.new
  config.storage = Bluesky::OauthStore.new
  config.logger = Rails.logger
end
DIDKit.default_resolver = Bluesky::Resolver.new(timeout: 5)

Rails.application.config.middleware.use OmniAuth::Builder do
  provider OmniAuth::Strategies::Bluesky
  # Mastodon OAuth (Dynamic)
  provider :mastodon, setup: true
end

OmniAuth.config.allowed_request_methods = %i[post get]
OmniAuth.config.silence_get_warning = true

# Capture opt-in only on the CSRF-validated POST initiation, never on callbacks or linking.
OmniAuth.config.before_request_phase = lambda do |env|
  request = Rack::Request.new(env)
  env['rack.session'][:remember_device_oauth] = {
    'provider' => env['omniauth.strategy'].name,
    'remember' => request.post? && request.params['remember_device'] == '1' && env['rack.session'][:user_id].nil?
  }
end
