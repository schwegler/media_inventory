# frozen_string_literal: true

require 'omniauth'

module OmniAuth
  module Strategies
    class Bluesky
      include OmniAuth::Strategy

      option :name, 'atproto'

      uid { @authorization.did }
      info { { did: @authorization.did } }
      credentials do
        { token: @authorization.access_token, refresh_token: @authorization.refresh_token, dpop_key: @bound_key }
      end

      def request_phase
        return fail!(:invalid_request) unless request.post?

        handle = request.params['bsky_handle'].presence || request.params['handle']
        result = client.authorize(handle: handle.to_s.strip, scope: BlueskyOauth::SCOPE)
        id = result.fetch(:session_id)
        state = client.session_manager.get_session(id).state_token
        attempts = session['bluesky.pending'] ||= {}
        attempts.shift while attempts.size >= 3
        attempts[state] = { 'id' => id, 'user' => session[:user_id], 'intent' => session.delete(:remember_device_oauth) }
        redirect result.fetch(:url)
      rescue AuthProto::Error, DIDKit::APIError, DIDKit::DIDError, DIDKit::FormatError, ArgumentError => e
        oauth_failure(e)
      end

      def callback_phase
        attempt = session.fetch('bluesky.pending', {}).delete(request.GET['state'])
        return fail!(:csrf_detected) unless attempt && attempt['user'] == session[:user_id]

        begin
          id = attempt.fetch('id')
          @authorization = client.handle_callback(request.GET, expected_session_id: id)
          @bound_key = BlueskyOauth.bound_key(client, id)
        rescue AuthProto::Error, ArgumentError => e
          return oauth_failure(e)
        ensure
          client.delete_session(id, revoke: false) if @authorization
        end
        session[:remember_device_oauth] = attempt['intent']
        super
      end

      private

      def client
        @client ||= BlueskyOauth.client(request.base_url)
      end

      def oauth_failure(error)
        # OAuth provider responses may contain request parameters and credentials.
        Rails.logger.warn("Bluesky authorization failed (#{error.class})")
        fail!(:bluesky_authorization_failed)
      end
    end
  end
end
