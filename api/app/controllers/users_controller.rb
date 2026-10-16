class UsersController < ApplicationController
  def me
    user = User.find_by(id: session[:user_id])

    if user
      render json: { id: user.id, name: user.name, email: user.email, household_id: user.household_id }
    else
      render json: { error: "not signed in" }, status: :unauthorized
    end
  end
end
