class Groups::AvatarsController < ApplicationController
    before_action :set_group

    include ActionView::RecordIdentifier # include dom_id method identifier
 
    def destroy

        @group.avatar.purge_later
       
        chat_header = "chat_header_#{@group.id}"
        avatar_big = "avatar_big_#{@group.id}"
        group_avatar = "group_avatar_#{@group.id}"

        user_ids = @group.users.pluck(:id)
       
        GroupUpdateJob.set(wait: 1.seconds).perform_later(
            @group.id, current_user, user_ids
        )
       
        respond_to do |format|
            format.turbo_stream { render "avatar/remove_image",
                locals: {avatar: "avatar_#{@group.id}", partial: "groups/group", 
                chat_header:, avatar_big:, instance_avatar: group_avatar, 
                instance: @group,  flash_notice: "Cover image was successfully removed from your data!"}
            }           
        end
    end

    private

    def set_group
        @group = Group.find(params[:group_id]) if user_signed_in?
    end 
end
