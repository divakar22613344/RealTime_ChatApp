module NotificationQueryRedis
    extend ActiveSupport::Concern
 
    def query_notifications_redis(c_user)
      redis_key = user_hash_name(c_user.id)

      $redis_pond.checkout do |redis|
        redis_hash = redis.hgetall(redis_key)

        # Convert the array of alternating keys and values to a proper Ruby hash
        converted_hash = Hash[redis_hash.map { |k, v| [k, v.to_i] }]

        return converted_hash
      end
    end
  end