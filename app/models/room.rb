class Room < ApplicationRecord
    has_many :conversants, dependent: :destroy
    validates :name, uniqueness: { case_sensitive: false }
    has_many :messages, as: :messageable, dependent: :destroy
end
