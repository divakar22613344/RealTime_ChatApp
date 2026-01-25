class UserModeChannel < ApplicationCable::Channel
  def subscribed
    reject unless current_user.present?
    self.class.mark_user_mode(current_user, "online")
  end

  def unsubscribed
    self.class.mark_user_mode(current_user, "offline")
  end

  def online(data)
    return unless current_user.present?
    self.class.mark_user_mode(current_user, "online")
  end

  def offline(data)
    return unless current_user.present?
    self.class.mark_user_mode(current_user, "offline")
  end

  def self.mark_user_mode(user, mode)
    return unless user.present?
    return if user.mode == mode

    user.update(mode: mode)

    Turbo::StreamsChannel.broadcast_replace_to(
      "user_mode",
      target: "user_mode_indicator_#{user.id}",
      partial: "users/mode",
      locals: { user: user }
    )

    Turbo::StreamsChannel.broadcast_replace_to(
      "user_mode",
      target: "group_user_mode_#{user.id}",
      partial: "group_users/group_user_mode",
      locals: { user: user }
    )

    user.groups.each do |group|
      count = group.users.where(mode: "online").count

      Turbo::StreamsChannel.broadcast_replace_to(
        "user_mode",
        target: "chat_header_members_#{group.id}",
        partial: "layouts/header/chat_header_members",
        locals: { instance: group, count: count }
      )
    end
  end
end
