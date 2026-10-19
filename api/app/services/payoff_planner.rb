class PayoffPlanner
  MAX_MONTHS = 1200 # 100 years; past this we call it "never"

  # roll_all: true  -> every debt's payment rolls when it's paid off (the big picture)
  # roll_all: false -> each debt follows its own roll_payment_on_payoff setting (focus)
  def initialize(debts:, strategy:, extra:, roll_all:)
    @strategy = strategy.to_s
    @extra = extra.to_d
    @items = debts.select { |d| d.current_balance.positive? }.map do |d|
      {
        id: d.id,
        balance: d.current_balance.to_d,
        rate: d.interest_rate.to_d,
        monthly_rate: d.interest_rate.to_d / 100 / 12,
        base: (d.planned_monthly_payment || d.min_monthly_payment || 0).to_d,
        rolls: roll_all || d.roll_payment_on_payoff
      }
    end
  end

  def run
    return nil if @items.empty?

    remaining = @items.map(&:dup)
    rolled = BigDecimal("0")
    total_interest = BigDecimal("0")
    months = 0

    while remaining.any? && months < MAX_MONTHS
      months += 1

      # 1. interest builds
      remaining.each do |i|
        interest = (i[:balance] * i[:monthly_rate]).round(2)
        i[:balance] += interest
        total_interest += interest
      end

      # 2. each debt makes its own payment
      spare = @extra + rolled
      remaining.each do |i|
        pay = [ i[:base], i[:balance] ].min
        i[:balance] -= pay
        spare += i[:base] - pay if i[:rolls] # unused part of a final payment frees up too
      end

      # 3. spare money goes to the strategy's target, then the next one
      order(remaining.select { |i| i[:balance].positive? }).each do |i|
        break unless spare.positive?
        pay = [ spare, i[:balance] ].min
        i[:balance] -= pay
        spare -= pay
      end

      # 4. anything paid off rolls its payment forward from next month
      done, remaining = remaining.partition { |i| i[:balance] <= 0 }
      done.each { |i| rolled += i[:base] if i[:rolls] }
    end

    finished = remaining.empty?
    {
      months: finished ? months : nil,
      payoff_on: finished ? Date.current.beginning_of_month.advance(months: months) : nil,
      total_interest: total_interest
    }
  end

  private

    def order(items)
      if @strategy == "avalanche"
        items.sort_by { |i| [ -i[:rate], i[:balance], i[:id] ] }
      else
        items.sort_by { |i| [ i[:balance], -i[:rate], i[:id] ] }
      end
    end
end
