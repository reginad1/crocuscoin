class DebtsController < ApplicationController
  before_action :require_login

  rescue_from ActiveRecord::RecordNotFound do
    render json: { errors: [ "Debt not found" ] }, status: :not_found
  end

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

  def update
    debt = current_household.debts.find(params[:id])

    if debt.update(update_params)
      render json: debt
    else
      render json: { errors: debt.errors.full_messages }, status: :unprocessable_entity
    end
  end
  def destroy
    debt = current_household.debts.find(params[:id])
    debt.destroy!
    head :no_content
  end

  private

    def debt_params
      params.require(:debt).permit(
        :name, :kind, :current_balance, :starting_balance, :interest_rate,
        :min_monthly_payment, :planned_monthly_payment, :due_day,
        :credit_limit, :payment_mode, :focused, :roll_payment_on_payoff
      )
    end

    def update_params
      params.require(:debt).permit(
        :name, :kind, :starting_balance, :interest_rate,
        :min_monthly_payment, :planned_monthly_payment, :due_day,
        :credit_limit, :payment_mode, :credit_limit, :payment_mode, :focused, :roll_payment_on_payoff
      )
    end
end
