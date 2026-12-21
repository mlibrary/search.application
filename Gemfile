source "https://rubygems.org"

gem "sinatra"
gem "sinatra-flash"
gem "sinatra-contrib"
gem "puma"
gem "rackup"
gem "canister"
gem "omniauth"
gem "omniauth_openid_connect"
gem "ostruct"
gem "sidekiq"
gem "benchmark"
gem "alma_rest_client",
  git: "https://github.com/mlibrary/alma_rest_client",
  tag: "alma_rest_client/v2.2.0"
gem "mlibrary_search_parser",
  git: "https://github.com/mlibrary/mlibrary_search_parser",
  branch: "main"
gem "pry" # for mlibrary_search_parser
gem "activesupport"
gem "semantic_logger"
gem "twilio-ruby"
gem "mail"
gem "addressable"
gem "debug"
gem "mini_magick"
gem "concurrent-ruby", require: "concurrent"
gem "httpx"

gem "opentelemetry-sdk"
gem "opentelemetry-instrumentation-all"
gem "opentelemetry-exporter-otlp"

group :metrics do
  gem "yabeda-puma-plugin"
  gem "yabeda-prometheus", ">= 0.9.1"
  gem "prometheus-client"
end

group :development, :test do
  gem "faker"
  gem "ruby-prof"
end

group :test do
  gem "rspec"
  gem "rack-test"
  gem "simplecov"
  gem "simplecov-lcov"
  gem "webmock"
  gem "rspec-temp_dir"
end

group :development do
  gem "standard"
  gem "ruby-lsp"
  gem "yard"
end
