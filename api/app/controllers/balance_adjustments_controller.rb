class BalanceAdjustmentsController < ApplicationController
  before_action :require_login

  rescue_from ActiveRecord::RecordNotFound do
    render json: { errors: [ "Debt not found" ] }, status: :not_found
  end

  def create
    debt = current_household.debts.find(params[:debt_id])
    new_balance = parse_balance(params.dig(:balance_adjustment, :new_balance))

    if new_balance.nil?
      return render json: { errors: [ "Enter a balance of 0 or more" ] }, status: :unprocessable_entity
    end

    debt.check_in!(new_balance, user: current_user, note: params.dig(:balance_adjustment, :note))
    render json: { debt: debt.reload }, status: :created
  end

  private

    def parse_balance(raw)
      value = BigDecimal(raw.to_s)
      value >= 0 ? value : nil
    rescue ArgumentError
      nil
    end
end
