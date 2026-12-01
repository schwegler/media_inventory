# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Bluesky authorization', type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:issuer) { 'https://auth.example.org' }
  let(:pds) { 'https://pds.example.org' }
  let(:did) { 'did:plc:abcdefghijklmnopqrstuvwx' }
  let(:handle) { 'reader.example.org' }
  let(:client_id) { 'https://trove.example.org/client-metadata.json' }
  let(:request_uri) { 'urn:ietf:params:oauth:request_uri:example' }
  let(:par_requests) { [] }

  def json_reply(data, status: 200, nonce: nil)
    { status: status, headers: { 'Content-Type' => 'application/json', 'DPoP-Nonce' => nonce }.compact,
      body: data.to_json }
  end

  def discovery
    { issuer: issuer, authorization_endpoint: "#{issuer}/authorize", token_endpoint: "#{issuer}/token",
      pushed_authorization_request_endpoint: "#{issuer}/par", response_types_supported: ['code'],
      grant_types_supported: %w[authorization_code refresh_token], code_challenge_methods_supported: ['S256'],
      token_endpoint_auth_methods_supported: %w[private_key_jwt none],
      token_endpoint_auth_signing_alg_values_supported: ['ES256'],
      scopes_supported: ['atproto', 'transition:generic'], authorization_response_iss_parameter_supported: true,
      require_pushed_authorization_requests: true, dpop_signing_alg_values_supported: ['ES256'],
      client_id_metadata_document_supported: true }
  end

  def start_sign_in
    post '/auth/atproto', params: { bsky_handle: handle }
    expect(URI(response.location).path).to eq('/authorize')
    query = Rack::Utils.parse_query(URI(response.location).query)
    expect(query).to eq('client_id' => client_id, 'request_uri' => request_uri)
  end

  def proof(request)
    jwt = request.headers.fetch('Dpop')
    header = JWT.decode(jwt, nil, false).last
    [JWT.decode(jwt, JWT::JWK.import(header.fetch('jwk')).public_key, true, algorithm: 'ES256').first, header.fetch('jwk')]
  end

  before do
    host! 'trove.example.org'
    https!
    allow(Resolv).to receive(:getaddresses).and_return(['8.8.8.8'])
    allow(DIDKit.default_resolver).to receive(:resolve_handle_by_dns).with(handle).and_return(did)
    stub_request(:get, "https://plc.directory/#{did}").to_return(
      headers: { 'Content-Type' => 'application/did+ld+json' }, body: {
        id: did, alsoKnownAs: ["at://#{handle}"],
        service: [{ id: '#atproto_pds', type: 'AtprotoPersonalDataServer', serviceEndpoint: pds }]
      }.to_json
    )
    stub_request(:get, "#{pds}/.well-known/oauth-protected-resource").to_return(
      json_reply({ resource: pds, authorization_servers: [issuer] })
    )
    stub_request(:get, "#{issuer}/.well-known/oauth-authorization-server").to_return(json_reply(discovery))
    stub_request(:post, "#{issuer}/par").to_return do |req|
      par_requests << req
      if par_requests.one?
        json_reply({ error: 'use_dpop_nonce' }, status: 400, nonce: 'first-nonce')
      else
        json_reply({ request_uri: request_uri, expires_in: 90 }, status: 201, nonce: 'next-nonce')
      end
    end
    allow(BlueskyPublicProfile).to receive(:fetch).with(did).and_return('handle' => handle)
  end

  it 'pushes a signed request, retries the nonce, then exchanges the code with the same session key and PKCE verifier' do
    get '/client-metadata.json'
    key = response.parsed_body.fetch('jwks').fetch('keys').sole
    expect(key).not_to have_key('d')
    start_sign_in
    pushed = Rack::Utils.parse_query(par_requests.last.body)
    expect(pushed).to include('redirect_uri' => 'https://trove.example.org/auth/atproto/callback', 'login_hint' => handle,
                              'scope' => 'atproto transition:generic', 'code_challenge_method' => 'S256')
    assertion = pushed.fetch('client_assertion')
    claims, signing_header = JWT.decode(assertion, JWT::JWK.import(key).public_key, true, algorithm: 'ES256')
    expect(claims).to include('iss' => client_id, 'sub' => client_id, 'aud' => issuer)
    expect(signing_header.fetch('kid')).to eq(key.fetch('kid'))
    par_proof, par_key = proof(par_requests.last)
    expect(par_proof).to include('nonce' => 'first-nonce', 'htu' => "#{issuer}/par")

    stub_request(:post, "#{issuer}/token").to_return do |req|
      values = Rack::Utils.parse_query(req.body)
      digest = Digest::SHA256.digest(values.fetch('code_verifier'))
      expect(Base64.urlsafe_encode64(digest, padding: false)).to eq(pushed.fetch('code_challenge'))
      expect(proof(req).last).to eq(par_key)
      json_reply({ token_type: 'DPoP', sub: did, access_token: 'test-access', refresh_token: 'test-refresh',
                   expires_in: 3600, scope: 'atproto transition:generic' }, nonce: 'token-nonce')
    end

    get '/auth/atproto/callback', params: { code: 'one-use-code', state: pushed.fetch('state'), iss: issuer }
    expect(response).to redirect_to(root_path)
    user = User.find_by!(bsky_did: did)
    expect(user.bsky_access_token).to eq('test-access')
    bound_key = JWT::JWK.new(BlueskyOauth.resource_key(user)).export.stringify_keys
    expect(bound_key.slice('x', 'y')).to eq(par_key.slice('x', 'y'))
    expect(session[:user_id]).to eq(user.id)
  end

  it 'rejects a mismatched issuer before exchanging the code' do
    start_sign_in
    state = Rack::Utils.parse_query(par_requests.last.body).fetch('state')
    get '/auth/atproto/callback', params: { code: 'wrong', state: state, iss: pds }
    expect(URI(response.location).path).to eq('/auth/failure')
    expect(a_request(:post, "#{issuer}/token")).not_to have_been_made
    expect(session[:user_id]).to be_nil
  end

  it 'returns the reader to Trove if the provider refuses the pushed request' do
    stub_request(:post, "#{issuer}/par").to_return(json_reply({ error: 'invalid_client' }, status: 400, nonce: 'nonce'))
    post '/auth/atproto', params: { handle: handle }
    expect(URI(response.location).path).to eq('/auth/failure')
    follow_redirect!
    expect(response).to redirect_to(login_path)
    expect(flash[:alert]).to include('start a new sign-in')
  end

  it 'rejects an expired authorization without exchanging its code' do
    start_sign_in
    state = Rack::Utils.parse_query(par_requests.last.body).fetch('state')
    travel 16.minutes do
      get '/auth/atproto/callback', params: { code: 'expired', state: state, iss: issuer }
      expect(URI(response.location).path).to eq('/auth/failure')
      expect(a_request(:post, "#{issuer}/token")).not_to have_been_made
    end
  end

  it 'rejects a callback without the initiating browser session' do
    get '/auth/atproto/callback', params: { code: 'wrong', state: 'unknown', iss: issuer }
    expect(URI(response.location).path).to eq('/auth/failure')
    expect(a_request(:post, "#{issuer}/token")).not_to have_been_made
  end
end
