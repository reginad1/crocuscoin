class HouseholdsController < ApplicationController
  before_action :require_login

  def show
    render json: {
      id: current_household.id,
      name: current_household.name,
      members: current_household.users.order(:created_at).map { |u| { id: u.id, name: u.name, email: u.email } },
      pending_invitations: current_household.invitations.usable.map do |i|
        { id: i.id, email: i.email, expires_at: i.expires_at }
      end
    }
  end
end
