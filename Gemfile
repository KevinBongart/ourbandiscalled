source "https://rubygems.org"
ruby File.read(".ruby-version").chomp

# Only the Rails frameworks this app actually loads (see config/application.rb).
# Action Cable, Action Mailer, Action Mailbox, Action Text, Active Job and
# Active Storage are deliberately omitted.
gem "actionpack", "~> 8.1"
gem "actionview", "~> 8.1"
gem "activemodel", "~> 8.1"
gem "activerecord", "~> 8.1"
gem "railties", "~> 8.1"

gem "faraday"
gem "faraday-follow_redirects"
gem "faraday-retry"
gem "newrelic_rpm"
gem "nokogiri"
gem "pg"
gem "propshaft"
gem "puma"

group :development, :test do
  gem "erb_lint", "~> 0.9", require: false
  gem "pry-byebug"
  gem "pry-rails"
  gem "rspec-rails"
  gem "rspec_junit_formatter"
end

group :development do
  gem "brakeman", require: false
  gem "bundler-audit", require: false
  gem "listen"
  gem "idiomatic-rails", github: "KevinBongart/idiomatic-rails", require: false
  gem "rubocop-rails-omakase", require: false
  gem "web-console"
end

group :test do
  gem "axe-core-rspec"
  gem "capybara"
  gem "selenium-webdriver"
  gem "vcr"
  gem "webmock"
end
