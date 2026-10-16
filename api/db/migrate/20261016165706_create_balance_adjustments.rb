class CreateBalanceAdjustments < ActiveRecord::Migration[8.1]
  def change
    create_table :balance_adjustments do |t|
      t.references :household, null: false, foreign_key: true
      t.references :debt, null: false, foreign_key: true
      t.references :user, null: true, foreign_key: true
      t.decimal :amount, precision: 12, scale: 2, null: false        # signed: new balance minus old
      t.decimal :balance_after, precision: 12, scale: 2, null: false
      t.text    :note
      t.date    :occurred_on, null: false
      t.timestamps
    end
  end
end
