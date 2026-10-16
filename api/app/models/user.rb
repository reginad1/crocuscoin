class User < ApplicationRecord
  belongs_to :household, optional: true
  has_many :contributions, dependent: :nullify

  def self.from_omniauth(auth, invitation: nil)
    user = find_or_initialize_by(provider: auth.provider, uid: auth.uid)
    user.email = auth.info.email
    user.name = auth.info.name

    joining = invitation&.for?(auth.info.email) && user.can_join?(invitation.household)
    user.household = invitation.household if joining
    user.household ||= Household.new(name: "#{auth.info.name.to_s.split.first || 'My'}'s household")

    user.save!
    invitation.accept! if joining
    user
  end

  def can_join?(household)
    return false if household_id == target.id
    household.nil? || (household.users.count <= 1 && household.debts.none?)
  end
end
