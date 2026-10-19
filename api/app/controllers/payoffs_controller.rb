class PayoffsController < ApplicationController
  before_action :require_login

  # GET /api/payoff            -> uses the household's saved extra
  # GET /api/payoff?extra=750  -> "what if", nothing is saved
  def show
    extra = params.key?(:extra) ? parse_amount(params[:extra]) : current_household.extra_monthly_payment

    if extra.nil?
      return render json: { errors: [ "Enter an amount of 0 or more" ] }, status: :unprocessable_entity
    end

    render json: { extra: extra, scenarios: current_household.payoff_scenarios(extra: extra) }
  end

  private

    def parse_amount(raw)
      value = BigDecimal(raw.to_s)
      value >= 0 && value < 1_000_000 ? value : nil
    rescue ArgumentError
      nil
    end
end
