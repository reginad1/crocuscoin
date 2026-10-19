class StrategiesController < ApplicationController
  before_action :require_login

  def show
    render json: payload
  end

  def update
    household = current_household

    if household.update(params.require(:household).permit(:strategy, :focus_count, :extra_monthly_payment))
      render json: payload
    else
      render json: { errors: household.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # Sets focus to exactly what the strategy suggests
  def apply
    ids = current_household.suggested_focus.map(&:id)

    Debt.transaction do
      current_household.debts.where.not(id: ids).update_all(focused: false)
      current_household.debts.where(id: ids).update_all(focused: true)
    end

    render json: payload
  end

  private

    def payload
      household = current_household
      {
        strategy: household.strategy,
        focus_count: household.focus_count,
        extra_monthly_payment: household.extra_monthly_payment,
        suggested_ids: household.suggested_focus.map(&:id)
      }
    end
end
