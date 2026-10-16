class Invitation < ApplicationRecord
  belongs_to :household
  belongs_to :invited_by, class_name: "User"

  has_secure_token # fills in `token` automatically on create

  before_validation { self.email = email.to_s.strip.downcase }

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :expires_at, presence: true

  scope :usable, -> { where(accepted_at: nil).where("expires_at > ?", Time.current) }

  def for?(other_email)
    email.casecmp?(other_email.to_s.strip)
  end

  def accept!
    update!(accepted_at: Time.current)
  end
end
