class Household < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :debts, dependent: :destroy
  has_many :balance_adjustments, dependent: :destroy
  has_many :savings_goals, dependent: :destroy
  has_many :contributions, dependent: :destroy
  has_many :invitations, dependent: :destroy

  validates :name, presence: true
end
