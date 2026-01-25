class LastMessageJob < ApplicationJob
  queue_as :default

  def perform(messageable_type:, messageable_id:, body:)
   messageable = messageable_type.constantize.find_by(id: messageable_id)
    return unless messageable

    case messageable_type
    when "Room"
      ids = messageable.conversants.pluck(:user_id)

      ids.each do |id|
        recipient_id = (ids - [id]).first
        Turbo::StreamsChannel.broadcast_replace_to(
          "user_#{id}_channel",
          target: "last_message_user_#{recipient_id}",
          partial: "users/last_message",
          locals: {
            message: body,
            recipient_id: recipient_id
          }
        )
      end

    when "Group"
      Turbo::StreamsChannel.broadcast_replace_to(
        "last_message_group_#{messageable.id}",
        target: "last_message_group_#{messageable.id}",
        partial: "groups/last_message",
        locals: {
          message: body,
          recipient_id: messageable.id
        }
      )
    end
  end
end
