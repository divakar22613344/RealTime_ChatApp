class UsersController < ApplicationController
    include NotificationQueryRedis
    def show
        @users = current_user.added_users
        @groups = current_user.added_groups

        @user = User.find(params[:id])

        @message = current_user.messages.build
        @room_name = get_name(@user, current_user)
       
    
        @current_room = Room.where(name: @room_name).first || Room.create_named_room([@user, current_user], @room_name)
        @messages = @current_room.messages.order(created_at: :asc)

        DeleteUnreadCountJob.perform_later(@current_room, current_user)
        @users_notifications = query_notifications_redis(current_user)
    end

    def check_unread_notifications
       
        @user = User.find(params[:id])
        @room_name = get_name(@user, current_user)
        @current_room = Room.where(name: @room_name).first || Room.create_private_room([@user, current_user], @room_name)
    
        DeleteUnreadCountJob.set(wait: 1.second).perform_later(@current_room, current_user)
    end

    private

    def get_name(user1,user2)
      user = [user1,user2].sort
      return "#{user[0].id}_#{user[1].id}"  #"1_2"
    end

end
