class GroupsController < ApplicationController
    def show
        @users = current_user.added_users
        @groups = current_user.added_groups
        
        @current_group = Group.find(params[:id])
        @group_users = @current_group.users
   
        @message = current_user.messages.build
        @messages = @current_group.messages.order(created_at: :asc)
    end
end
