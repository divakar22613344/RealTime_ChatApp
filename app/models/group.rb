class Group < ApplicationRecord

    after_create_commit :add_admin
    after_create_commit do
      broadcast_prepend_later_to(
        "all_groups_#{self.admin_id}",
        target: "groups",
        partial: "groups/group",
        locals: { current_user: User.find(self.admin_id) }
        )
    end

    after_destroy_commit :broadcast_group_deletion

    has_one_attached :avatar
    
    belongs_to :admin, class_name: 'User', foreign_key: 'admin_id'

    has_many :group_users, dependent: :destroy
    has_many :users, through: :group_users

    has_many :contacts, as: :contactable, dependent: :destroy

    has_many :messages, as: :messageable, dependent: :destroy

    def self.find_groups(search_item)

        begin
           groups = where("name ~* :s", {s: search_item })
           return nil if groups.empty?
           return groups
     
         rescue => exception
             return nil
         end
     
     end
     
     private

     def add_admin
         self.group_users.create(user_id: self.admin_id)
     end

     def broadcast_group_deletion
       # Broadcast to each user in the group to redirect them
       self.users.each do |user|
         Turbo::StreamsChannel.broadcast_render_to(
           "user_#{user.id}_channel",
           partial: "groups/deleted_notification"
         )
       end
     end
end