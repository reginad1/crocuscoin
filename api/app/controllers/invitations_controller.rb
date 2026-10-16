class InvitationsController < ApplicationController
  before_action :require_login

  def create
    invitation = current_household.invitations.new(
      email: params.dig(:invitation, :email),
      invited_by: current_user,
      expires_at: 7.days.from_now
    )

    if invitation.save
      link = "#{ENV.fetch('FRONTEND_URL', 'http://localhost:5173')}/?invite=#{invitation.token}"
      render json: { invitation: { id: invitation.id, email: invitation.email }, link: link }, status: :created
    else
      render json: { errors: invitation.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
