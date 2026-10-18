namespace :payments do
  desc "Log this month's payment for automatic debts that are due"
  task log_due: :environment do
    logged = 0

    Debt.status_active.payment_mode_automatic.find_each do |debt|
      logged += 1 if debt.log_auto_payment!
    rescue => e
      puts "Skipped #{debt.name} (##{debt.id}): #{e.message}"
    end

    puts "Logged #{logged} automatic payment(s) on #{Date.current}"
  end
end
