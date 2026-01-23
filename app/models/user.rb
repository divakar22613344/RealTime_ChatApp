class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Polymorphic association for contacts
  has_many :contacts, dependent: :destroy
  has_many : conversants, dependent: :destroy
end
