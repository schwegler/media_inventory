# frozen_string_literal: true

class AddBlueskyOauthState < ActiveRecord::Migration[8.1]
  def change
    create_table :bluesky_oauth_entries, id: :string do |t|
      t.text :value, null: false
      t.datetime :expires_at, null: false, index: true
    end
    add_column :users, :bsky_dpop_key, :text
  end
end
