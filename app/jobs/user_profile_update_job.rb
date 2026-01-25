class UserProfileUpdateJob < ApplicationJob
  queue_as :default

  def perform(user_id)   
   
    user = User.find(user_id)     
    contact_users = user.added_users
    friends_ids = contact_users.pluck(:id)

      if friends_ids
        friends_ids.each do |friend_id|

        # Broadcast the updated list of groups to the specific user's stream
        Turbo::StreamsChannel.broadcast_update_to(
          "user_#{friend_id}_channel", # Create a unique stream per friend
          target: "user_profile_#{user_id}", # Update only the one div element
          partial: "users/user",
          locals: { user:, current_user: user }
        )
        end
      end
  end
end
