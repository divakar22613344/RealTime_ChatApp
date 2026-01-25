# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  # def new
  #   super
  # end

  def create
    super do |user|
      # After Devise successfully logs the user in, call mark_user_online
      UserModeChannel.mark_user_mode(user, "online")
    end
  end

  # DELETE /resource/sign_out
  def destroy
    if current_user
      UserModeChannel.mark_user_mode(current_user, "offline") # Mark user offline
    end
    super # Call Devise's original destroy method
  end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end
end
