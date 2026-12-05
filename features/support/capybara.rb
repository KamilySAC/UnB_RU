# features/support/capybara.rb
require "capybara/rails"
require "selenium-webdriver"

# Contorno para o Chrome 158+, que recusa a origem "*" usada pelo Capybara 3.40
# ao limpar a sessão entre cenários ("invalid argument: * is not a valid URL").
# Remover quando o Capybara publicar a correção.
module LimpezaCompativelComChrome
  # Limpa a sessão do navegador; se o Chrome recusar a limpeza total, apaga só os cookies.
  #
  # Argumentos:: nenhum.
  # Retorno:: o resultado da limpeza padrão, ou o da navegação para about:blank no contorno.
  # Efeitos colaterais:: no contorno, apaga os cookies e abre about:blank.
  def reset!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError => erro
    raise unless erro.message.include?("is not a valid URL")

    browser.manage.delete_all_cookies
    browser.navigate.to("about:blank")
  end
end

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

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options).tap do |driver|
    # O Capybara só aplica as adaptações do Chrome quando o navegador abre. Por isso abrimos
    # o navegador antes (driver.browser) e só então aplicamos o contorno por cima delas.
    driver.browser
    driver.extend(LimpezaCompativelComChrome)
  end
end

# Use rack_test for plain scenarios and the headless driver for @javascript.
Capybara.default_driver    = :rack_test
Capybara.javascript_driver = :ci_headless_chrome

# Reasonable default wait for async JS.
Capybara.default_max_wait_time = 5
