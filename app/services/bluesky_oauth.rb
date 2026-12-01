# frozen_string_literal: true

class BlueskyOauth
  SCOPE = 'atproto transition:generic'
  KEY_CONTEXT = 'trove.bluesky.session-key'

  def self.client(origin)
    configure_encryption
    document = metadata(origin)
    key = JWT::JWK.new(private_key).export(include_private: true).stringify_keys
    key['kid'] = document.fetch('jwks').fetch('keys').first.fetch('kid')
    AuthProto::Client.new(client_id: document.fetch('client_id'), redirect_uri: document.fetch('redirect_uris').first,
                          metadata: document, signing_key: key)
  end

  def self.metadata(origin)
    origin = 'https://trove.schweg.xyz' if Rails.env.production?
    id = ENV['BSKY_CLIENT_ID'].presence || "#{origin}/client-metadata.json"
    public_key = JWT::JWK.new(private_key).export.stringify_keys
    if ENV['BSKY_JWK'].present?
      configured = JSON.parse(ENV.fetch('BSKY_JWK'))
      unless configured.is_a?(Hash) && configured['kid'].is_a?(String) && configured['kid'].present? &&
             configured.slice('kty', 'crv', 'x', 'y') == public_key.slice('kty', 'crv', 'x', 'y')
        raise AuthProto::InvalidClientMetadata, 'Configured Bluesky keys do not match'
      end

      public_key['kid'] = configured.fetch('kid')
    end
    { 'client_id' => id, 'client_name' => 'Media Inventory',
      'redirect_uris' => [URI.join(id, '/auth/atproto/callback').to_s], 'scope' => SCOPE,
      'grant_types' => %w[authorization_code refresh_token], 'response_types' => ['code'],
      'token_endpoint_auth_method' => 'private_key_jwt', 'token_endpoint_auth_signing_alg' => 'ES256',
      'application_type' => 'web', 'dpop_bound_access_tokens' => true,
      'jwks' => { 'keys' => [public_key.merge('use' => 'sig', 'alg' => 'ES256')] } }
  rescue JSON::ParserError, URI::Error
    raise AuthProto::InvalidClientMetadata, 'Invalid Bluesky client metadata'
  end

  def self.configure_encryption
    ENV['ATPROTO_MASTER_KEY'] ||= Base64.strict_encode64(
      Rails.application.key_generator.generate_key('trove/bluesky/oauth-state/v1', 32)
    )
  end
  private_class_method :configure_encryption

  def self.private_key
    pem = ENV['BSKY_PRIVATE_KEY'].presence
    if pem
      key = OpenSSL::PKey::EC.new(pem.gsub('\\n', "\n"))
      return key if key.private? && key.group.curve_name == 'prime256v1'

      raise AuthProto::InvalidClientMetadata, 'Bluesky requires a private P-256 signing key'
    end
    raise AuthProto::InvalidClientMetadata, 'Bluesky signing key is missing' if Rails.env.production?

    @private_key ||= OpenSSL::PKey::EC.generate('prime256v1')
  rescue OpenSSL::PKey::PKeyError
    raise AuthProto::InvalidClientMetadata, 'Invalid Bluesky signing key'
  end

  def self.bound_key(client, session_id)
    key = client.session_manager.get_session(session_id).dpop_key.private_jwk
    AuthProto::Encryption::Service.new.encrypt(JSON.generate(key), context: KEY_CONTEXT).to_json
  end

  def self.resource_key(user)
    return private_key if user.bsky_dpop_key.blank?

    configure_encryption
    envelope = JSON.parse(user.bsky_dpop_key, symbolize_names: true)
    jwk = AuthProto::Encryption::Service.new.decrypt(envelope, context: KEY_CONTEXT)
    JWT::JWK.import(JSON.parse(jwk)).signing_key
  end
end
