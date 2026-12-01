# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'ClientMetadata', type: :request do
  describe 'GET /client-metadata.json' do
    it 'preserves the configured public key ID and canonical callback on alternate hosts' do
      key = OpenSSL::PKey::EC.generate('prime256v1')
      jwk = JWT::JWK.new(key).export.stringify_keys.merge('kid' => 'published-key')
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:[]).with('BSKY_PRIVATE_KEY').and_return(key.to_pem)
      allow(ENV).to receive(:[]).with('BSKY_CLIENT_ID').and_return('https://canonical.example.org/client-metadata.json')
      allow(ENV).to receive(:[]).with('BSKY_JWK').and_return(jwk.to_json)
      allow(ENV).to receive(:fetch).with('BSKY_JWK').and_return(jwk.to_json)
      get client_metadata_path
      expect(response.parsed_body.fetch('redirect_uris')).to eq(['https://canonical.example.org/auth/atproto/callback'])
      expect(response.parsed_body.dig('jwks', 'keys').sole).to include(jwk)
    end

    it 'returns http success' do
      get client_metadata_path
      expect(response).to have_http_status(:success)
    end
  end
end
