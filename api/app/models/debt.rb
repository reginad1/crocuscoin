class Debt < ApplicationRecord
  belongs_to :household
  has_many :contributions, as: :contributable, dependent: :destroy
  has_many :balance_adjustments, dependent: :destroy

  enum :kind, { card: "card", loan: "loan", mortgage: "mortgage", other: "other" }, prefix: true
  enum :status, { active: "active", paid_off: "paid_off" }, prefix: true
  enum :payment_mode, { manual: "manual", automatic: "automatic" }, prefix: true

  validates :name, presence: true
  validates :starting_balance, :current_balance, numericality: { greater_than_or_equal_to: 0 }
  validates :interest_rate, numericality: { greater_than_or_equal_to: 0 }
  validates :due_day, inclusion: { in: 1..31 }, allow_nil: true

  # Rough interest for one month at the current balance (interest_rate is a percent)
  def estimated_monthly_interest
    (current_balance * interest_rate / 100 / 12).round(2)
  end

  # 0.0 to 1.0, for the thaw
  def progress
    return 0.0 if starting_balance.zero?
    ((starting_balance - current_balance) / starting_balance).clamp(0, 1).to_f
  end

  # Positive amount = a payment's principal; negative = reversing one
  def apply_principal!(amount)
    new_balance = [ current_balance - amount, 0 ].max
    update!(
      current_balance: new_balance,
      status: new_balance.zero? ? "paid_off" : "active",
      paid_off_on: new_balance.zero? ? (paid_off_on || Date.current) : nil
    )
  end

  # Set the balance to what the statement says, and keep a record of the difference
  def check_in!(new_balance, user: nil, note: nil)
    with_lock do
      difference = new_balance - current_balance
      next if difference.zero?

      balance_adjustments.create!(
        household: household,
        user: user,
        amount: difference,
        balance_after: new_balance,
        note: note.presence,
        occurred_on: Date.current
      )
      apply_principal!(-difference) # reuses the same balance and paid-off logic as payments
    end
  end

  def as_json(options = {})
    super(options).merge(
      "progress" => progress,
      "estimated_monthly_interest" => estimated_monthly_interest
    )
  end
end
