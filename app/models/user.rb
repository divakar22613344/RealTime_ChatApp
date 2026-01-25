class User < ApplicationRecord

  has_one_attached :avatar
  
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Polymorphic association for contacts
  has_many :contacts, dependent: :destroy

  has_many :messages, dependent: :destroy

  has_many :conversants, dependent: :destroy

  # :admin_groups is not a physical table but rather an association name used in the User model to facilitate the relationship 
  # between users and groups where users act as admins. 
  has_many :admin_groups, class_name: 'Group', foreign_key: 'admin_id'

  has_many :group_users
  has_many :groups, through: :group_users  # ✅ This lets us call `user.groups`

  enum :mode, [:offline, :online], default: :offline

  # Define associations for added users and groups separately
  has_many :added_users, through: :contacts, source: :contactable, source_type: 'User'
  has_many :added_groups, through: :contacts, source: :contactable, source_type: 'Group'

  # User.not_in_group(provide specific group)
  # and they are in the contacts list of the current_user
  scope :not_in_group, ->(group, c_user) { where(id: c_user.added_users.select(:id))
                                          .where.not(id: group.users.select(:id)) }
  

  def self.find_users(search_item)
    begin   
      users = where("name ~* :s OR email ~* :s", {s: search_item })

      return nil if users.empty?
      return users

    rescue => exception
        return nil
    end
  end
 
  def except_current_user(users)
    users.reject { |user| user.id == self.id }
  end

  def mode_color(mode)
    mode_classes = {
      "online" => "bg-green-500",
      "offline" => "bg-gray-300"
    }   
    mode_classes.fetch(mode, "bg-gray-300")
  end

end
