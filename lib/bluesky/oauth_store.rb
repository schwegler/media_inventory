# frozen_string_literal: true

module Bluesky
  # Shared, short-lived SDK state for sign-in across Rails workers and restarts.
  class OauthStore < AuthProto::Storage::Interface
    # SDK storage methods have prescribed names and boolean return values.
    # rubocop:disable-next Naming/PredicateMethod
    def set(key, value, ttl: nil)
      cleanup_expired_records
      validate_key(key)
      validate_ttl(ttl)
      # Completed credentials are transferred to the user immediately; expire any orphan after a crash.
      result = BlueskyOauthEntry.upsert({ id: digest(key), value: value, expires_at: (ttl || 900).seconds.from_now })
      result.rows.any?
    end

    def get(key)
      BlueskyOauthEntry.where(id: digest(key), expires_at: Time.current..).pick(:value)
    end

    # rubocop:disable-next Naming/PredicateMethod
    def delete(key)
      BlueskyOauthEntry.where(id: digest(key)).delete_all.positive?
    end

    def exists?(key)
      !get(key).nil?
    end

    def with_lock(key, ttl: 30)
      id = digest("lease:#{key}")
      owner = SecureRandom.uuid
      cleanup_expired_records
      lease = BlueskyOauthEntry.insert_all([{ id: id, value: owner, expires_at: ttl.seconds.from_now }], returning: [:id])
      raise AuthProto::Storage::LockError, 'Authorization in progress' if lease.rows.empty?

      begin
        yield
      ensure
        BlueskyOauthEntry.where(id: id, value: owner).delete_all
      end
    end

    def cleanup_expired_records
      BlueskyOauthEntry.where(expires_at: ..Time.current).delete_all
    end

    private

    def digest(key)
      Digest::SHA256.hexdigest(key)
    end
  end
end
