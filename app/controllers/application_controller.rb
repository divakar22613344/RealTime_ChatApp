class ApplicationController < ActionController::Base
  helper_method :last_message_room
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :authenticate_user!

  before_action :configure_permitted_parameters, if: :devise_controller?
  
  private

  def last_message_room(user1,user2)
      user = [user1,user2].sort

      #"1_2"
      name = "#{user[0].id}_#{user[1].id}"
      return Room.find_by(name: )&.messages&.last&.body
    end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name])
    devise_parameter_sanitizer.permit(:sign_up, keys: [:avatar])
    devise_parameter_sanitizer.permit(:account_update, keys: [:avatar])
  end
end
