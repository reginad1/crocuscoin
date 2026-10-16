class SessionsController < ApplicationController
  def create
    invite_token = request.env["omniauth.params"]&.dig("invite")
    invitation = Invitation.usable.find_by(token: invite_token) if invite_token.present?
  
    user = User.from_omniauth(request.env["omniauth.auth"], invitation: invitation)
    session[:user_id] = user.id
    redirect_to frontend_url, allow_other_host: true
  end
  
  def failure
    redirect_to "#{frontend_url}?auth=failed", allow_other_host: true
  end
  
  private
  
  def frontend_url
    ENV.fetch("FRONTEND_URL", "http://localhost:5173")
  end
end
