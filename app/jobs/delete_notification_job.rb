class DeleteNotificationJob < ApplicationJob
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
            "delete_unread_count_user_#{id}",
            target: "delete_notifications",
            partial: "layouts/notifications/delete_notification_redis",
            locals: {
              recipient_id: id,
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
            "delete_group_unread_user_#{id}",
            target: "delete_notifications",
            partial: "layouts/notifications/delete_notification_redis",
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
