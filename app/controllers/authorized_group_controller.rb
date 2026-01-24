class AuthorizedGroupController < ApplicationController
    before_action :set_current_group
  
    private
  
    def set_current_group
      if (params[:controller] == "groups" && params[:id].present?) 
        @current_group = Group.find(params[:id]) 
        authorize_group_member
      end
    end
  
    def authorize_group_member
      unless @current_group.users.include?(current_user) || @current_group.admin_id == current_user.id
        flash[:danger] = "You are not a member of this group!"
        redirect_to root_path
      end
    end
  end
  