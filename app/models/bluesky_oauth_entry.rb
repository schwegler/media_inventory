# frozen_string_literal: true

class BlueskyOauthEntry < ApplicationRecord
  self.filter_attributes += %i[value]
end
