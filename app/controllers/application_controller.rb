class ApplicationController < ActionController::Base
  helper_method :mobile_device?, :tablet_device?, :desktop_device?,
                :last_message_room, :redis_add_notification,
                :redis_delete_notification
  
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :authenticate_user!   
  

  before_action :configure_permitted_parameters, if: :devise_controller?

  private

    # Sets @is_mobile and @is_desktop based on the User-Agent string.
    def detect_device
      @is_mobile = @browser.device.mobile?
      @is_desktop = !@is_mobile
    end

    # Returns true if the User-Agent matches common mobile device patterns.  
    def mobile_device?     
      mobile_regex = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i
      user_agent = request.user_agent
      return true if (user_agent.match?(mobile_regex) || /iPad(?:\s*Mini|\s*Air)?|iPad(?:.*CPU.*OS|.*Macintosh.*OS)/.match?(user_agent))
    end

    # Returns true if the request is not from a mobile device.
    def desktop_device?
      !mobile_device?
    end

    def last_message_room(user1,user2)
      user = [user1,user2].sort

      #"1_2"
      name = "#{user[0].id}_#{user[1].id}"
      return Room.find_by(name: )&.messages&.last&.body
    end

  # Returns the Redis hash key name for storing a user's unread notification counts.
  def user_hash_name(user_id)
    @user_hash_name = "#{Rails.env}_user_#{user_id}_connections"
  end

  # Generates the Redis hash field name based on message type and sender or group ID.
  def redis_field_name(messageable_type, sender_id, messageable_id)
    if messageable_type == "Room"
      "user_count_#{sender_id}"
    elsif messageable_type == "Group"
      "group_count_#{messageable_id}"
    end
  end

  # Updates the unread notification count in Redis for a recipient, incrementing or clearing as needed.
  def redis_add_notification(senderId, recipient_id, messageable_id, messageable_type)

    redis_key = user_hash_name(recipient_id) # user_1_connections 
    field = redis_field_name(messageable_type, senderId, messageable_id) # group_count_1 or user_count_2
    return @updated_counts = {} unless field
 
    $redis_pond.checkout do |redis|
      @updated_counts = redis.hgetall(redis_key)
     
      @updated_counts.delete_if { |_key, value| value.to_i == 0 }
      puts "### REDIS array updated_counts #{recipient_id} = #{@updated_counts}"
     
      if recipient_id.to_i != senderId.to_i     
       
        # increase the hash by 1
        redis.hincrby(redis_key, field, 1)
        @updated_counts[field] = @updated_counts[field].to_i + 1
       
      elsif recipient_id == senderId.to_i         
        redis.hdel(redis_key, field)
        @updated_counts.delete_if { |key, value| key == field }
      end

      puts "### @updated_counts = #{@updated_counts}"

      return @updated_counts
    end

  end

  def redis_delete_notification(senderId, recipient_id, messageable_id, messageable_type)     

    redis_key = user_hash_name(recipient_id)
    field = redis_field_name(messageable_type, senderId, messageable_id)
    return @updated_counts = {} unless field

    # READ THE DATA FROM REDIS
    $redis_pond.checkout do |redis|

      @updated_counts = redis.hgetall(redis_key)

      if @updated_counts[field].to_i > 0               
        redis.hincrby(redis_key, field, -1)
        @updated_counts[field] = @updated_counts[field].to_i - 1
      end

      redis.hdel(redis_key, field) if @updated_counts[field].to_i == 0

      return @updated_counts
    end

  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name])
    devise_parameter_sanitizer.permit(:sign_up, keys: [:avatar])
    devise_parameter_sanitizer.permit(:account_update, keys: [:avatar])
  end
end
