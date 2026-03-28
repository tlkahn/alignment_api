source "https://rubygems.org"

gem "rails", "~> 8.1.3"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"

# Pagination
gem "kaminari"

# Postgres full-text search
gem "pg_search"

# JSON serialization
gem "alba"

# CORS
gem "rack-cors"

# Reduces boot times through caching
gem "bootsnap", require: false

gem "tzinfo-data", platforms: %i[windows jruby]

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "shoulda-matchers"
end
