class AddFocusAndStrategy < ActiveRecord::Migration[8.1]
  def change
    add_column :debts, :focused, :boolean, null: false, default: false
    add_column :households, :strategy, :string, null: false, default: "snowball"
    add_column :households, :focus_count, :integer, null: false, default: 3
    add_index :debts, [ :household_id, :focused ]
  end
end
