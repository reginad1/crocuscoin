class Debt < ApplicationRecord
  belongs_to :household
  has_many :contributions, as: :contributable, dependent: :delete_all
  has_many :balance_adjustments, dependent: :destroy

  enum :kind, { card: "card", loan: "loan", mortgage: "mortgage", other: "other" }, prefix: true
  enum :status, { active: "active", paid_off: "paid_off" }, prefix: true
  enum :payment_mode, { manual: "manual", automatic: "automatic" }, prefix: true

  before_validation { self.interest_rate ||= 0 }
  before_save :skip_this_month_when_switched_to_automatic

  validates :name, presence: true
  validates :starting_balance, :current_balance, numericality: { greater_than_or_equal_to: 0 }
  validates :interest_rate, numericality: { greater_than_or_equal_to: 0 }
  validates :due_day, inclusion: { in: 1..31 }, allow_nil: true

  scope :focused, -> { where(focused: true) }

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
      paid_off_on: new_balance.zero? ? (paid_off_on || Date.current) : nil,
      focused: paid_off ? false : focused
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

  # This month's due date, pulled back to the last day of short months
  def due_date_for(date = Date.current)
    return nil if due_day.nil?
    date.change(day: [ due_day, date.end_of_month.day ].min)
  end

  def auto_payment_amount
    amount = planned_monthly_payment || min_monthly_payment
    return nil if amount.nil? || amount <= 0
    [ amount, current_balance ].min
  end

  # Logs this month's payment if it's due and hasn't been logged yet.
  # Returns the new contribution, or nil if there was nothing to do.
  def log_auto_payment!(today = Date.current)
    with_lock do # reloads the row, so two runs can't double-log
      due = due_date_for(today)
      next unless status_active? && payment_mode_automatic?
      next if due.nil? || today < due
      next if created_at.to_date > due
      next if last_auto_logged_on && last_auto_logged_on >= due

      amount = auto_payment_amount
      next if amount.nil? || amount.zero?

      contribution = household.contributions.create!(
        contributable: self, amount: amount, paid_on: due, source: "auto"
      )
      update!(last_auto_logged_on: due)
      contribution
    end
  end

  # If you flip a debt to automatic after this month's due date has passed,
  # start from next month instead of logging a payment you already made by hand
  def skip_this_month_when_switched_to_automatic
    return unless payment_mode_changed? && payment_mode_automatic?

    due = due_date_for(Date.current)
    return unless due && due <= Date.current
    return if last_auto_logged_on && last_auto_logged_on >= due

    self.last_auto_logged_on = due
  end
end
