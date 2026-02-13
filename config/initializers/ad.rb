require 'net/ldap'

AD_CONFIG = {
  host: ENV.fetch('AD_HOST', 'dc01.company.local'),
  port: ENV.fetch('AD_PORT', 636).to_i,
  encryption: {
    method: :simple_tls,
    tls_options: { verify_mode: OpenSSL::SSL::VERIFY_PEER }
  },
  auth: {
    method: :simple,
    username: ENV.fetch('AD_BIND_DN'),
    password: ENV.fetch('AD_BIND_PASSWORD')
  },
  base_dn: ENV.fetch('AD_BASE_DN', 'OU=Users,DC=company,DC=local'),
  search: {
    page_size: 1000,
    timeout: 30,
    attributes: %w[
      sAMAccountName givenName sn middleName displayName mail
      telephoneNumber mobile title department company
      thumbnailPhoto whenChanged whenCreated userAccountControl
      objectGUID distinguishedName
    ]
  },
  sync: {
    interval: 15,
    batch_size: 500
  }
}.freeze

Rails.logger.info("✅ Active Directory configured: #{AD_CONFIG[:host]}")
