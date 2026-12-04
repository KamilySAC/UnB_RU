# features/support/hooks.rb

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
