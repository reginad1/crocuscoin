class Contribution < ApplicationRecord
  CONTRIBUTABLE_TYPES = %w[Debt SavingsGoal].freeze

  belongs_to :household
  belongs_to :contributable, polymorphic: true
  belongs_to :user, optional: true

  enum :source, { manual: "manual", auto: "auto" }, prefix: true

  # nil means "not provided", so we estimate it below
  attribute :interest_amount, default: nil

  before_validation :estimate_interest, on: :create

  validates :contributable_type, inclusion: { in: CONTRIBUTABLE_TYPES }
  validates :amount, numericality: { greater_than: 0 }
  validates :interest_amount, numericality: { greater_than_or_equal_to: 0 }
  validates :paid_on, presence: true
  validate :interest_within_amount
  validate :same_household

  after_create  { apply_to_balance(principal) }
  after_update  { apply_to_balance(principal - previous_principal) }
  after_destroy { apply_to_balance(-principal) }

  def principal
    amount - interest_amount
  end

  def as_json(options = {})
    super(options).merge("principal" => principal)
  end

  private

    def previous_principal
      amount_before_last_save - interest_amount_before_last_save
    end

    def estimate_interest
      return unless interest_amount.nil?
      self.interest_amount =
        if contributable.is_a?(Debt)
          [ contributable.estimated_monthly_interest, amount.to_d ].min
        else
          0
        end
    end

    def apply_to_balance(delta)
      return if delta.zero?
      contributable.with_lock { contributable.apply_principal!(delta) }
    end

    def interest_within_amount
      return if amount.nil? || interest_amount.nil?
      errors.add(:interest_amount, "can't be more than the payment") if interest_amount > amount
    end

    def same_household
      return if contributable.nil?
      errors.add(:contributable, "must belong to your household") unless contributable.household_id == household_id
    end
end
