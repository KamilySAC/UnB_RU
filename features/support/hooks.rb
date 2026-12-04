# features/support/hooks.rb  (new file)
After do
  Capybara.reset_sessions!
end
