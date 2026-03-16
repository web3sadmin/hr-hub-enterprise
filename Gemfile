source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.3.0'

# CORE - WITH MYSQL
gem 'rails', '~> 7.1.3'
gem 'mysql2', '~> 0.5.6'     # ONLY MYSQL! НИКАКОГО POSTGRESQL!
gem 'puma', '~> 6.4'
gem 'bootsnap', require: false

# ACTIVE DIRECTORY
gem 'net-ldap', '~> 0.19'

# JOBS & SCHEDULING
gem 'sidekiq', '~> 7.2'
gem 'whenever', '~> 1.0', require: false

# FRONTEND
gem 'tailwindcss-rails', '~> 2.3'
gem 'turbo-rails', '~> 2.0'
gem 'stimulus-rails', '~> 1.3'

# AUTHORIZATION
gem 'devise', '~> 4.9'

# PAGINATION
gem 'pagy', '~> 43.4'

group :development, :test do
  gem 'dotenv-rails', '~> 3.0'
  gem 'debug', '~> 1.9'
end

group :development do
  gem 'web-console', '~> 4.2'
end
