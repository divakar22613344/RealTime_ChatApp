class MessagesController < ApplicationController
    def create
        messageable = Room.find_by(id: params[:room_id]) || Group.find_by(id: params[:group_id])

        if messageable
            @message = messageable.messages.build(
                body: params[:message][:body],
                user_id: current_user.id,
                attachments: params[:message][:attachments]
                )

            if @message.save
                
                @display_delButton = (@message.user_id == current_user.id) ? true : false                   
           
                # Add Delete Button to the current_user chat room/group
                Turbo::StreamsChannel.broadcast_replace_to(
                    "user_#{current_user.id}_channel",
                    target: "message_#{@message.id}",
                    partial: "messages/message",
                    locals: {
                    message: @message,
                    delButton: @display_delButton
                    }
                )
                if (@message.messageable_type == "Group")
                    # Add Delete Button to the group admin 
                    Turbo::StreamsChannel.broadcast_replace_to(
                        "user_#{messageable.admin_id}_channel",
                        target: "message_#{@message.id}",
                        partial: "messages/message",
                        locals: {
                        message: @message,
                        delButton: true
                        }
                    )
                end                 

                # Update the last message previews
                LastMessageJob.perform_later(
                    messageable_type: @message.messageable_type,
                    messageable_id: @message.messageable_id,
                    body: @message.body
                    )
                
                # Update the unread message count
                AddUnreadNotificationJob.perform_later(
                    messageable_type: @message.messageable_type,
                    messageable_id: @message.messageable_id,
                    sender_id: current_user.id
                    )

            else
                flash[:danger] = @message.errors.full_messages.join(", ")
                redirect_back(fallback_location: root_path)
               
            end
        else
            flash[:alert] = "A message cannot be created"
            redirect_back fallback_location: root_path
        end       
    end

    def destroy
        begin
            message = Message.find(params[:id])

            # Find the body of the latest message (excluding the one being destroyed)
            last_message_body = message.messageable.messages
                                        .where.not(id: message.id)
                                        .order(id: :desc)
                                        .limit(1)
                                        .pluck(:body)
                                        .first
                                        .presence || ""

            # Enqueue broadcast job with messageable context
            LastMessageJob.perform_later(
                messageable_type: message.messageable_type,
                messageable_id: message.messageable_id,
                body: last_message_body
            )


            # Update the unread message count
            DeleteNotificationJob.perform_later(
                sender_id: current_user.id,
                messageable_type: message.messageable_type,
                messageable_id: message.messageable_id
            )
            
            message.destroy if message
            
        rescue
            ActiveRecord::RecordNotFound
            flash[:error] = "Message doesn't exist"
        end
    end
end
