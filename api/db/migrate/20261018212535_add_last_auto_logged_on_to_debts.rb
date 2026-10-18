class AddLastAutoLoggedOnToDebts < ActiveRecord::Migration[8.1]
  def change
    add_column :debts, :last_auto_logged_on, :date
  end
end
