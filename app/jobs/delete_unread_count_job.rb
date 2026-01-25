class DeleteUnreadCountJob < ApplicationJob
  queue_as :default

   def perform(current_model, c_user)
    $redis_pond.checkout do |redis|
     
      redis_key = "#{Rails.env}_user_#{c_user.id}_connections"
      field = determine_redis_field(current_model, c_user.id)
      return unless redis_key || field

      printf("redis_key = %s!\n", redis_key)
      printf("field deleted = %s!\n", field)

      redis.hdel(redis_key, field)
    end
  end

  private

  def determine_redis_field(current_model, id)
    case current_model.class.name
    when "Room"
      numbers = current_model.name.scan(/\d+/).map(&:to_i)
      sender_id = numbers.reject { |n| n == id.to_i }.first
      "user_count_#{sender_id}"
    when "Group"
      "group_count_#{current_model.id}"
    end
  end
end
