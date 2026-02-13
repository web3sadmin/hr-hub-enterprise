class Employee < ApplicationRecord
  validates :username, presence: true, uniqueness: true
  validates :email, presence: true
  validates :first_name, :last_name, presence: true
  
  scope :active, -> { where(active: true) }
  scope :birthday_today, -> {
    where("MONTH(birth_date) = ? AND DAY(birth_date) = ?", 
          Date.today.month, Date.today.day)
  }
  
  def full_name
    [last_name, first_name, middle_name].compact.join(' ')
  end
  
  def sync_from_ad!
    ad = ADService.new
    user = ad.find_by_username(username)
    return false unless user
    
    update(
      email: user[:mail]&.first&.to_s&.downcase,
      first_name: user[:givenName]&.first&.to_s,
      last_name: user[:sn]&.first&.to_s,
      middle_name: user[:middleName]&.first&.to_s,
      full_name: user[:displayName]&.first&.to_s,
      phone: user[:telephoneNumber]&.first&.to_s,
      mobile_phone: user[:mobile]&.first&.to_s,
      position: user[:title]&.first&.to_s,
      department: user[:department]&.first&.to_s,
      company: user[:company]&.first&.to_s,
      active: !(user[:userAccountControl]&.first.to_i & 2 == 2),
      last_sync_at: Time.current
    )
  end
end
