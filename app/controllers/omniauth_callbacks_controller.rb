# frozen_string_literal: true

class OmniAuthCallbacksController < ApplicationController
  skip_before_action :verify_authenticity_token, only: %i[setup atproto mastodon]

  def setup
    return render plain: 'Setup complete', status: 404 if Rails.env.test?

    req = request.env['omniauth.strategy'].request
    setup_mastodon(req) if request.env['omniauth.strategy'].name == 'mastodon'
  end

  def mastodon
    auth = request.env['omniauth.auth']
    user = find_or_initialize_mastodon_user(auth)

    user.mastodon_server = auth.extra.server
    user.mastodon_access_token = auth.credentials.token
    user.mastodon_refresh_token = auth.credentials.refresh_token

    if user.new_record?
      user.name = auth.info.name || auth.info.nickname
      user.username = User.generate_unique_username(auth.info.nickname)
      user.email = auth.info.email
      # Generate a random password for new OAuth users
      user.password = SecureRandom.hex(16)
    end
    user.save!

    finish_oauth_login(user, 'mastodon')
    redirect_to discovery_destination(root_path), notice: 'Successfully connected to Mastodon!'
  end

  def atproto
    auth = request.env['omniauth.auth']

    did = auth.uid || auth.info.did
    profile = BlueskyPublicProfile.fetch(did)
    handle = bluesky_handle(profile, auth)

    user = current_user || User.find_by(bsky_did: did) || User.new

    previous_handle = user.bsky_handle if user.bsky_did == did
    user.bsky_did = did
    user.bsky_handle = handle || previous_handle.presence || did
    user.bsky_access_token = auth.credentials.token
    user.bsky_dpop_key = auth.credentials.dpop_key
    user.bsky_refresh_token = auth.credentials.refresh_token

    initialize_bluesky_profile(user, auth, profile) if user.new_record?
    user.save!

    finish_oauth_login(user, 'atproto')
    redirect_to discovery_destination(root_path), notice: 'Successfully connected to Bluesky!'
  end

  def failure
    if params[:strategy] == 'atproto'
      return redirect_to login_path, alert: 'Bluesky sign-in could not finish. Check your handle and start a new sign-in.'
    end

    redirect_to root_path, alert: "Authentication failed: #{params[:message]}"
  end

  private

  def bluesky_handle(profile, auth)
    profile['handle'].presence || auth.info.nickname.presence || auth.info.handle.presence
  end

  def initialize_bluesky_profile(user, auth, profile)
    user.name = (profile['displayName'].presence || auth.info.name.presence || user.bsky_handle).first(50)
    user.username = User.generate_unique_username(user.bsky_handle)
    user.password = SecureRandom.hex(16)
  end

  # rubocop:disable-next Metrics/AbcSize
  def setup_mastodon(req)
    server = req.params['mastodon_server'] || request.params['mastodon_server'] || session[:mastodon_server]
    if server.blank?
      # Secure error response: avoid echoing parameter payloads back to the client
      render plain: 'Mastodon server required.', status: 400
      return
    end

    session[:mastodon_server] = server

    callback_url = url_for(action: :mastodon, controller: 'omniauth_callbacks', only_path: false)
    callback_url.sub!(%r{/setup$}, '/callback')

    app = MastodonAppRegistration.register(server, callback_url)
    unless app
      render plain: "Failed to register application on #{server}", status: 500
      return
    end

    request.env['omniauth.strategy'].options.client_id = app.client_id
    request.env['omniauth.strategy'].options.client_secret = app.client_secret
    request.env['omniauth.strategy'].options.client_options.site = "https://#{app.server}"
    request.env['omniauth.strategy'].options.scope = 'read write'
    render plain: 'Setup complete', status: 404
  end

  def find_or_initialize_mastodon_user(auth)
    user = current_user || User.find_by(mastodon_uid: auth.uid) || User.new
    user.mastodon_uid = auth.uid
    user
  end
end
