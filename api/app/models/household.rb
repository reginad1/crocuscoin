class Household < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :debts, dependent: :destroy
  has_many :balance_adjustments, dependent: :destroy
  has_many :savings_goals, dependent: :destroy
  has_many :contributions, dependent: :destroy
  has_many :invitations, dependent: :destroy

  validates :name, presence: true
  validates :focus_count, numericality: { only_integer: true, in: 1..10 }
  validates :extra_monthly_payment, numericality: { greater_than_or_equal_to: 0 }

  enum :strategy, { snowball: "snowball", avalanche: "avalanche" }, prefix: true, validate: true

  # The debts the chosen strategy would put in focus right now
  def suggested_focus
    open_debts = debts.status_active.to_a

    ordered =
      if strategy_avalanche?
        open_debts.sort_by { |d| [ -d.interest_rate, d.current_balance, d.id ] }
      else
        open_debts.sort_by { |d| [ d.current_balance, -d.interest_rate, d.id ] }
      end

    ordered.first(focus_count)
  end

  # Dates for both banners. Focus covers only focused debts; "all" covers everything.
  def payoff_scenarios(extra: extra_monthly_payment)
    {
      focus: scenarios_for(debts.status_active.focused, extra, roll_all: false),
      all: scenarios_for(debts.status_active, extra, roll_all: true)
    }
  end

private

  def scenarios_for(scope, extra, roll_all:)
    list = scope.to_a
    return nil if list.empty?

    run = lambda do |strategy_name, amount|
      PayoffPlanner.new(debts: list, strategy: strategy_name, extra: amount, roll_all: roll_all).run
    end

    {
      current: run.call(strategy, 0),
      with_extra: extra.to_d.positive? ? run.call(strategy, extra) : nil,
      snowball: run.call("snowball", extra),
      avalanche: run.call("avalanche", extra)
    }
  end
end
