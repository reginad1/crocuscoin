class CreateCoreSchema < ActiveRecord::Migration[8.1]
  def change
    create_table :households do |t|
      t.string :name, null: false
      t.timestamps
    end
  
    add_reference :users, :household, foreign_key: true, null: true
  
    create_table :debts do |t|
      t.references :household, null: false, foreign_key: true
      t.string  :name, null: false
      t.string  :kind, null: false, default: "other"
      t.decimal :starting_balance, precision: 12, scale: 2, null: false
      t.decimal :current_balance, precision: 12, scale: 2, null: false
      t.decimal :interest_rate, precision: 6, scale: 3, null: false, default: 0
      t.decimal :min_monthly_payment, precision: 12, scale: 2
      t.decimal :planned_monthly_payment, precision: 12, scale: 2
      t.integer :due_day
      t.decimal :credit_limit, precision: 12, scale: 2
      t.string  :status, null: false, default: "active"
      t.string  :payment_mode, null: false, default: "manual"
      t.date    :paid_off_on
      t.integer :priority
      t.timestamps
    end
    add_index :debts, [:household_id, :status]
  
    create_table :savings_goals do |t|
      t.references :household, null: false, foreign_key: true
      t.string  :name, null: false
      t.decimal :goal_amount, precision: 12, scale: 2, null: false
      t.decimal :current_amount, precision: 12, scale: 2, null: false, default: 0
      t.decimal :monthly_contribution, precision: 12, scale: 2
      t.integer :due_day
      t.decimal :interest_rate, precision: 6, scale: 3, null: false, default: 0
      t.string  :status, null: false, default: "active"
      t.string  :payment_mode, null: false, default: "manual"
      t.timestamps
    end
    add_index :savings_goals, [:household_id, :status]
  
    create_table :contributions do |t|
      t.references :household, null: false, foreign_key: true
      t.references :contributable, polymorphic: true, null: false
      t.references :user, null: true, foreign_key: true
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.decimal :interest_amount, precision: 12, scale: 2, null: false, default: 0
      t.date    :paid_on, null: false
      t.string  :source, null: false, default: "manual"
      t.text    :note
      t.timestamps
    end
    add_index :contributions, [:household_id, :paid_on]
  end
end
