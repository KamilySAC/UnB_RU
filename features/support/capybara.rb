# features/support/capybara.rb
require "capybara/rails"
require "selenium-webdriver"

Capybara.register_driver :ci_headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless=new")           # Chrome 109+ requires =new
  options.add_argument("--no-sandbox")             # required in GH Actions containers
  options.add_argument("--disable-dev-shm-usage")  # /dev/shm is small in CI
  options.add_argument("--disable-gpu")
  options.add_argument("--window-size=1400,1400")

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.javascript_driver = :ci_headless_chrome

# features/support/hooks.rb
After do
  Capybara.reset_sessions!
end
