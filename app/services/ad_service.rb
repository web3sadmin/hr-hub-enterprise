class ADService
  attr_reader :config

  def initialize(config = AD_CONFIG)
    @config = config
    @connection_pool = AD::ConnectionPool.new(config)
  end

  def healthy?
    with_connection { |ldap| ldap.bind }
    true
  rescue
    false
  end

  def find_by_username(username)
    with_connection do |ldap|
      filter = Net::LDAP::Filter.and(
        Net::LDAP::Filter.eq('objectClass', 'user'),
        Net::LDAP::Filter.eq('sAMAccountName', username)
      )
      
      result = ldap.search(
        base: config[:base_dn],
        filter: filter,
        size: 1
      )
      result&.first
    end
  end

  def authenticate(username, password)
    user = find_by_username(username)
    return false unless user
    
    dn = user[:distinguishedName].first
    auth_ldap = Net::LDAP.new(config.except(:auth))
    auth_ldap.auth(dn, password)
    auth_ldap.bind
  end

  def search_with_pagination(page: 1, per_page: 1000)
    filter = Net::LDAP::Filter.and(
      Net::LDAP::Filter.eq('objectClass', 'user'),
      Net::LDAP::Filter.eq('objectCategory', 'person'),
      Net::LDAP::Filter.neq('sAMAccountName', '*$*')
    )

    results = []
    total = 0

    with_connection do |ldap|
      ldap.search(
        base: config[:base_dn],
        filter: filter,
        attributes: config[:search][:attributes]
      ) do |entry|
        total += 1
        results << entry
      end
    end

    start_idx = (page - 1) * per_page
    {
      results: results[start_idx, per_page] || [],
      total: total,
      page: page,
      per_page: per_page,
      total_pages: (total.to_f / per_page).ceil
    }
  end

  def full_sync
    Rails.logger.info("🔄 Starting FULL sync")
    
    stats = { created: 0, updated: 0, errors: 0 }
    page = 1
    
    loop do
      result = search_with_pagination(page: page, per_page: config[:sync][:batch_size])
      break if result[:results].empty?
      
      result[:results].each do |entry|
        process_user(entry, stats)
      end
      
      page += 1
      break if page > result[:total_pages]
    end
    
    Rails.logger.info("✅ FULL sync completed: #{stats}")
    stats
  end

  private

  def with_connection(&block)
    @connection_pool.with_connection(&block)
  end

  def process_user(entry, stats)
    username = entry[:sAMAccountName]&.first&.to_s&.downcase
    return unless username.present?
    
    employee = Employee.find_or_initialize_by(username: username)
    attributes = map_attributes(entry)
    
    if employee.new_record?
      employee.assign_attributes(attributes)
      employee.save!
      stats[:created] += 1
    else
      employee.assign_attributes(attributes)
      if employee.changed?
        employee.save!
        stats[:updated] += 1
      end
    end
  rescue => e
    stats[:errors] += 1
    Rails.logger.error("Error processing #{username}: #{e.message}")
  end

  def map_attributes(entry)
    {
      username: entry[:sAMAccountName]&.first&.to_s&.downcase,
      email: entry[:mail]&.first&.to_s&.downcase,
      first_name: entry[:givenName]&.first&.to_s,
      last_name: entry[:sn]&.first&.to_s,
      middle_name: entry[:middleName]&.first&.to_s,
      full_name: entry[:displayName]&.first&.to_s,
      phone: entry[:telephoneNumber]&.first&.to_s,
      mobile_phone: entry[:mobile]&.first&.to_s,
      position: entry[:title]&.first&.to_s,
      department: entry[:department]&.first&.to_s,
      company: entry[:company]&.first&.to_s,
      active: account_enabled?(entry),
      distinguished_name: entry[:distinguishedName]&.first&.to_s
    }
  end

  def account_enabled?(user)
    uac = user[:userAccountControl]&.first.to_i
    (uac & 2) != 2
  end
end
