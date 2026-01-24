class GroupUser < ApplicationRecord
  belongs_to :group
  belongs_to :user

  scope :all_except_admin, ->(admin_id) { where.not(user_id: admin_id) }
end
