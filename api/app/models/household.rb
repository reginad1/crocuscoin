class Household < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :debts, dependent: :destroy
  has_many :balance_adjustments, dependent: :destroy
  has_many :savings_goals, dependent: :destroy
  has_many :contributions, dependent: :destroy
  has_many :invitations, dependent: :destroy

  validates :name, presence: true
  validates :focus_count, numericality: { only_integer: true, in: 1..10 }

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
end
