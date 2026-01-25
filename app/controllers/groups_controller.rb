class GroupsController < AuthorizedGroupController
    before_action :set_group, except: [:new, :create]
    include NotificationQueryRedis

    def new
        @group = Group.new
    end

    def create

        @group = Group.create(name: params[:group][:name], admin_id: current_user.id, avatar: params[:group][:avatar])

        if @group.persisted?

            # add group to the contacts of the admin
            current_user.added_groups << @group

            @groups = Group.all.order(created_at: :desc)   

        else
            render :new, status: :unprocessable_entity
        end
    end

    def edit        
    end

    def update

        if params[:group][:name].present? 
         
             if params[:group][:avatar].present?
                 @group.update(name: params[:group][:name], avatar: params[:group][:avatar]) 
             else @group.update(name: params[:group][:name]) 
             end
        end

        user_ids = @group.users.pluck(:id)

        GroupUpdateJob.set(wait: 1.seconds).perform_later(
            @group.id, current_user, user_ids
        )        
    end

    def destroy        
        user_ids = @group.group_users.pluck(:user_id)
        @group.destroy
       
        GroupDeleteBroadcastJob.set(wait: 1.seconds).perform_later(
           user_ids
        )
           
        respond_to do |format|
            format.html { redirect_to "/users/#{current_user.id}/contacts", notice: "Group was successfully destroyed." }
        end       
    end

    def show
        @users = current_user.added_users
        @groups = current_user.added_groups
        
        #@current_group = @group
        @group_users = @current_group.users
   
        @message = current_user.messages.build
        @messages = @current_group.messages.order(created_at: :asc)

        DeleteUnreadCountJob.perform_later(@current_group, current_user)
        @users_notifications = query_notifications_redis(current_user)
    end

    def check_unread_notifications
        @current_group = Group.find(params[:id])
        DeleteUnreadCountJob.set(wait: 1.second).perform_later(@current_group,current_user)
    end

    def add_users
        # So we use the scope to get the users, which are not in the provided group
        # and they are in the contacts list of the current user
        @users = User.not_in_group(@group, current_user)
    end
    
    def update_users
        user_ids = params[:user_ids] || []

        user_ids.each do |user_id|
            @group.group_users.find_or_create_by(user_id: user_id)
           
            # add the group to the contacts of the user_id
            user = User.find(user_id)           
            user.added_groups << @group unless user.added_groups.exists?(@group.id)
        end

        GroupUsersUpdateListJob.set(wait: 1.seconds).perform_later(
          @group.id, current_user, user_ids
        )

        respond_to do |format|
            format.turbo_stream { render_group_users_stream }
        end
    end

    def remove_users
        # We get the users_id array all users in the current group, except admin
        user_ids = @group.group_users.all_except_admin(@group.admin_id).pluck(:user_id)

        # Get the Users instances
        @users = User.where(id: user_ids)
    end

    def destroy_users
        user_ids = params[:user_ids] || []

        user_ids.each do |user_id|
            @group.group_users.find_by(user_id: user_id).destroy

            # Remove group from the contacts of the user_id
            user = User.find(user_id)           
            user.added_groups.delete(@group) if user.added_groups.exists?(@group.id)
        end
       

        GroupUsersUpdateListJob.set(wait: 1.seconds).perform_later(
          @group.id, current_user, user_ids
        )

       respond_to do |format|
            format.turbo_stream { render_group_users_stream }
        end
    end

    private

    def set_group
        @group = Group.find(params[:id])
    end
   
    def chat_header_id
        "chat_header_#{@group.id}"
    end
   
    def render_group_users_stream
        render turbo_stream: [
          turbo_stream.update(
            "group_users", partial: 'group_users/group_user', collection: @group.users, as: :group_user,
            locals: { current_user: current_user, current_group: @group }
          ),
          turbo_stream.update(
            chat_header_id, partial: 'layouts/header/chat_header', locals: { instance: @group }
          )
        ]
    end
end
