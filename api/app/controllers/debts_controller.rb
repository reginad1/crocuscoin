class DebtsController < ApplicationController
  before_action :require_login

  def index
    render json: current_household.debts.order(:name)
  end

  def create
    debt = current_household.debts.new(debt_params)
    debt.starting_balance ||= debt.current_balance

    if debt.save
      render json: debt, status: :created
    else
      render json: { errors: debt.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

    def debt_params
      params.require(:debt).permit(
        :name, :kind, :current_balance, :starting_balance, :interest_rate,
        :min_monthly_payment, :planned_monthly_payment, :due_day,
        :credit_limit, :payment_mode
      )
    end
end
