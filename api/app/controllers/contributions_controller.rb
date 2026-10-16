class ContributionsController < ApplicationController
  before_action :require_login

  rescue_from ActiveRecord::RecordNotFound do
    render json: { errors: [ "Not found" ] }, status: :not_found
  end

  def index
    debt = current_household.debts.find(params[:debt_id])
    render json: debt.contributions.order(paid_on: :desc, id: :desc)
  end

  def create
    debt = current_household.debts.find(params[:debt_id])

    contribution = current_household.contributions.new(
      contribution_params.merge(
        contributable: debt,
        user: current_user,
        source: "manual"
      )
    )

    if contribution.save
      render json: { contribution: contribution, debt: debt.reload }, status: :created
    else
      render json: { errors: contribution.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    contribution = current_household.contributions.find(params[:id])
    debt = contribution.contributable
    contribution.destroy!
    render json: { debt: debt.reload }
  end

  private

    def contribution_params
      params.require(:contribution).permit(:amount, :interest_amount, :paid_on, :note)
    end
end
