class SavingsGoal < ApplicationRecord
  belongs_to :household
  has_many :contributions, as: :contributable, dependent: :destroy

  enum :status, { active: "active", reached: "reached" }, prefix: true
  enum :payment_mode, { manual: "manual", automatic: "automatic" }, prefix: true

  validates :name, presence: true
  validates :goal_amount, numericality: { greater_than: 0 }
  validates :current_amount, numericality: { greater_than_or_equal_to: 0 }
  validates :due_day, inclusion: { in: 1..31 }, allow_nil: true

  def progress
    (current_amount / goal_amount).clamp(0, 1).to_f
  end

  def apply_principal!(amount)
    new_amount = [current_amount + amount, 0].max
    update!(
      current_amount: new_amount,
      status: new_amount >= goal_amount ? "reached" : "active"
    )
  end
end