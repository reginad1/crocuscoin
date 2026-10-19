class AddPayoffSettings < ActiveRecord::Migration[8.1]
  def change
    add_column :debts, :roll_payment_on_payoff, :boolean, null: false, default: true
    add_column :households, :extra_monthly_payment, :decimal, precision: 12, scale: 2, null: false, default: 0
  end
end
