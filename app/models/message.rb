class Message < ApplicationRecord
  belongs_to :user
  belongs_to :messageable, polymorphic: true
  has_many_attached :attachments, dependent: :destroy

  after_create_commit :broadcast_creation
  after_destroy_commit :broadcast_destroy

  private

  def broadcast_creation
    return unless self.messageable.present?

    # Broadcast message to all users (without delete button)
    Turbo::StreamsChannel.broadcast_append_to(
      self.messageable,
      target: "messages",
      partial: "messages/message",
      locals: { message: self, delButton: false } # Delete button hidden for everyone
    )
  end

  def broadcast_destroy
    broadcast_remove_to self.messageable if self.messageable.present?
  end
end
