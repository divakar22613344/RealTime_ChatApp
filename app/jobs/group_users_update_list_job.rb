class GroupUsersUpdateListJob < ApplicationJob
  queue_as :default

  def perform(group_id, current_user, user_ids)

    group = Group.find(group_id)
    group_users = group.users

        # Broadcast the updated list of group users
        Turbo::StreamsChannel.broadcast_update_to(
          group,
          target: "group_users",
          partial: "group_users/group_user",
          collection: group_users,
          locals: { current_user: current_user, group_users: group_users, current_group: group }
      )

      if user_ids
        user_ids.each do |user_id|
          # debugger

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
  end
end
