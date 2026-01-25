class GroupUpdateJob < ApplicationJob
  queue_as :default

  def perform(group_id, current_user, user_ids)

    group = Group.find(group_id)
    group_users = group.users

      if user_ids
        user_ids.each do |user_id|

        # Broadcast the updated list of groups to the specific user's stream
        Turbo::StreamsChannel.broadcast_update_to(
          "all_groups_#{user_id}", # Create a unique stream per user
          target: "groups",
          partial: "groups/group",
          collection: User.find(user_id).added_groups,
          locals: { current_user: current_user }
        )
        end
      end

      # Broadcast to the Chat_header the updated group
      Turbo::StreamsChannel.broadcast_update_to(
        group,
        target: "chat_header",
        partial: "layouts/header/chat_header",               
        locals: {instance: group}
    )

      # Broadcast to the Avatar Big the updated Avatar Image
      Turbo::StreamsChannel.broadcast_update_to(
        group,
        target: "avatar_big",
        partial: "layouts/avatar/avatar_big",               
        locals: {instance: group}
    )

      # Broadcast to the sidebar avatar
      Turbo::StreamsChannel.broadcast_update_to(
        group,
        target: "avatar_#{group.id}",
        partial: "layouts/avatar/avatar",               
        locals: {instance: group}
    )
  end
end
