class BalanceAdjustment < ApplicationRecord
  belongs_to :household
  belongs_to :debt
  belongs_to :user, optional: true

  validates :amount, :balance_after, :occurred_on, presence: true
end
