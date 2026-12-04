# features/support/capybara.rb
require "capybara/rails"
require "selenium-webdriver"

# ---------------------------------------------------------------------------
# Driver registration
# ---------------------------------------------------------------------------
# Headless Chrome with the flags required by containerized CI (GitHub Actions,
# Docker, etc.). Without these Chrome refuses to start:
#   --headless=new           : modern headless mode (Chrome 109+)
#   --no-sandbox             : GH Actions runs as root; sandbox cannot start
#   --disable-dev-shm-usage  : /dev/shm is tiny in CI, Chrome crashes otherwise
#   --disable-gpu            : avoids GPU init crashes on headless runners
Capybara.register_driver :ci_headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless=new")
  options.add_argument("--no-sandbox")
  options.add_argument("--disable-dev-shm-usage")
  options.add_argument("--disable-gpu")
  options.add_argument("--window-size=1400,1400")

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

# Use the headless driver for @javascript scenarios, and rack_test for the rest.
Capybara.default_driver    = :rack_test
Capybara.javascript_driver = :ci_headless_chrome

# Give Capybara a reasonable default wait for async JS.
Capybara.default_max_wait_time = 5

# ---------------------------------------------------------------------------
# Session reset between scenarios
# ---------------------------------------------------------------------------
# A @javascript scenario can leave a logged-in funcionário/estudante in the
# Chrome session. The next scenario (even a rack_test one) then hits
# `visit login_path` and gets redirected to the dashboard — the login form is
# never rendered, so steps that look for "Matrícula SIAPE ou usuário" fail.
#
# Resetting *before* and *after* each scenario guarantees a clean slate no
# matter which driver the previous scenario used or how cucumber-rails orders
# its own driver-switching hooks.
Around do |_scenario, block|
  Capybara.reset_sessions!
  block.call
  Capybara.reset_sessions!
end
