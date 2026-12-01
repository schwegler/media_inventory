# frozen_string_literal: true

module Bluesky
  # Pin each connection to a public IP while verifying TLS against the discovered hostname.
  class HttpClient
    OPTIONS = { scheme_whitelist: %w[https], http_options: { open_timeout: 4, read_timeout: 6, write_timeout: 6 },
                max_redirects: 0, allow_unfollowed_redirects: true }.freeze
    MAX_BYTES = 1.megabyte

    def get(url, headers = {}, follow_redirects: false)
      response = self.class.fetch(:get, url, headers: headers, max_redirects: follow_redirects ? 3 : 0)
      as_result(response)
    end

    def post(url, body: nil, headers: {})
      body = URI.encode_www_form(body) if body.is_a?(Hash)
      as_result(self.class.fetch(:post, url, headers: headers, body: body))
    end

    def self.fetch(method, url, **options)
      SsrfFilter.public_send(method, url, OPTIONS.merge(options)) do |response|
        buffer = +''
        response.read_body do |chunk|
          raise AuthProto::Error, 'Bluesky response too large' if buffer.bytesize + chunk.bytesize > MAX_BYTES

          buffer << chunk
        end
        response.body = buffer
      end
    rescue SsrfFilter::Error, IOError, SystemCallError, SocketError, Timeout::Error, OpenSSL::SSL::SSLError, URI::InvalidURIError
      raise AuthProto::Error, 'Could not reach a public Bluesky endpoint'
    end

    private

    def as_result(response)
      { status: response.code.to_i, headers: response.each_header.to_h, body: response.body }
    end
  end
end
