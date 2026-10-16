class ApplicationController < ActionController::API
  private

    def current_user
      @current_user ||= User.find_by(id: session[:user_id])
    end

    def current_household
      current_user&.household
    end

    def require_login
      render json: { error: "not signed in" }, status: :unauthorized unless current_household
    end
end
