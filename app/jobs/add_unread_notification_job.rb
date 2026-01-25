class AddUnreadNotificationJob < ApplicationJob
  queue_as :default

  def perform(messageable_type:, messageable_id:, sender_id:)
   messageable = messageable_type.constantize.find_by(id: messageable_id)
    return unless messageable

    case messageable_type
    when "Room"
      ids = messageable.conversants.pluck(:user_id)

      ids.each do |id|
        if id != sender_id
          Turbo::StreamsChannel.broadcast_update_to(
            "add_unread_count_to_user_#{id}",
            target: "add_notifications",
            partial: "layouts/notifications/add_notification_redis",
            locals: {
              recipient_id:  id,
              sender_id: sender_id,
              messageable_id: messageable_id,
              messageable_type: messageable_type
            }
          )
        end
      end

    when "Group"
      group = Group.find(messageable_id)
      group_users = group.users
      ids = group_users.pluck(:user_id)

      ids.each do |id|
        if id != sender_id

          Turbo::StreamsChannel.broadcast_update_to(
            "add_group_unread_user_#{id}",
            target: "add_notifications",
            partial: "layouts/notifications/add_notification_redis",
            locals: {
              recipient_id: id,
              sender_id: sender_id,
              messageable_id: messageable_id,
              messageable_type: messageable_type
            }
          )

        end
      end
    end
  end
end
