# frozen_string_literal: true

source 'https://rubygems.org'
ruby '3.4.13'

gem 'rails', '~> 8.1.4'

# CSV is a bundled gem in Ruby 3.4 and is required by import/export services.
gem 'csv', '~> 3.3'

# Use the Puma web server [https://github.com/puma/puma]
gem 'puma', '>= 8.1.4'

# Hotwire stack
gem 'importmap-rails'
gem 'stimulus-rails'
gem 'turbo-rails'

# Asset pipeline (Propshaft replaces Sprockets for Rails 8)
gem 'dartsass-rails'
gem 'propshaft'

# Active Storage image variant processing
gem 'image_processing', '~> 2.2'

# Building Psych requires libyaml headers (libyaml-dev in the production image).
gem 'psych', '~> 5.5'
gem 'rdoc', '>= 6.5.1.1'

gem 'sqlite3', '~> 2.10'

group :development, :test do
  gem 'brakeman'
  gem 'bundler-audit'
  gem 'rspec-rails', '~> 8.1'
  gem 'rubocop'
end

group :development do
  # Access an interactive console on exception pages or by calling 'console' anywhere in the code.
  gem 'foreman'
  gem 'web-console'
end

group :test do
  # Adds support for Capybara system testing and selenium driver
  gem 'capybara'
  gem 'selenium-webdriver'
  gem 'simplecov', require: false
end

group :production, :test do
  gem 'pg'
end

gem 'bcrypt', '~> 3.1'

gem 'kaminari', '~> 1.2'

gem 'atproto_client', '~> 0.1.5'
gem 'authproto', '0.3.0.beta6'
gem 'omniauth', '~> 2.4'
gem 'omniauth-oauth2', '~> 1.10'
gem 'omniauth-rails_csrf_protection', '~> 2.0'
gem 'rubyzip', '~> 3.4'
gem 'ssrf_filter', '~> 1.6'

gem 'administrate', '~> 1.0'

gem 'webmock', '~> 4.4', group: :test

gem 'dockerfile-rails', '>= 1.7', group: :development

gem 'hotwire-livereload', '~> 2.1', group: :development
