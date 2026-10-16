class SessionsController < ApplicationController
  def create
    invite_token = request.env["omniauth.params"]&.dig("invite")
    invitation = Invitation.usable.find_by(token: invite_token) if invite_token.present?

    user = User.from_omniauth(request.env["omniauth.auth"], invitation: invitation)
    session[:user_id] = user.id
    redirect_to "http://localhost:5173", allow_other_host: true
  end

  def failure
    redirect_to "http://localhost:5173?auth=failed", allow_other_host: true
  end

  def destroy
    reset_session
    head :no_content
  end
end
