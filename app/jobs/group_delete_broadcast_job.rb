class GroupDeleteBroadcastJob < ApplicationJob
  queue_as :default

  def perform(user_ids)

      if user_ids
        user_ids.each do |user_id|
          # debugger

          # Broadcast the updated list of groups to the specific user's stream
          Turbo::StreamsChannel.broadcast_update_to(
            "all_groups_#{user_id}", # Unique Turbo Stream for each user
            target: "groups",        # The DOM ID to update on the frontend
            partial: "groups/group", # The partial to render each group
            collection: User.find(user_id).added_groups # The list of groups to render
          )
        end
      end

  end
end
