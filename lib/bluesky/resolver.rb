# frozen_string_literal: true

module Bluesky
  class Resolver < DIDKit::Resolver
    private

    def get_response(url, _options = {})
      HttpClient.fetch(:get, url, max_redirects: 3)
    end
  end
end
