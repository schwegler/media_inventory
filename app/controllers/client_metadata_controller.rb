# frozen_string_literal: true

class ClientMetadataController < ApplicationController
  def show
    render json: BlueskyOauth.metadata(request.base_url)
  rescue AuthProto::InvalidClientMetadata
    head :service_unavailable
  end
end
