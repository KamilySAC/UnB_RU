# frozen_string_literal: true

require "spec_helper"

ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"

abort("Rails em modo produção!") if Rails.env.production?

require "rspec/rails"
require "shoulda/matchers"
require "database_cleaner/active_record"

# Garante que o schema do banco de testes esteja atualizado.
begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  config.fixture_paths = [ Rails.root.join("spec/fixtures") ]

  # DatabaseCleaner será responsável pela limpeza do banco.
  config.use_transactional_fixtures = false

  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  # ---------------------------------------------------------------------------
  # Helpers de teste
  # ---------------------------------------------------------------------------
  # FactoryBot: disponibiliza `create`, `build`, `build_stubbed`, `attributes_for`
  # em todos os specs (models, controllers, requests, etc.).
  config.include FactoryBot::Syntax::Methods

  # Devise: disponibiliza `sign_in` / `sign_out` em specs de controller.
  # Se o projeto usa Devise (o spec chama `sign_in estudante`), esta linha é
  # necessária. Se não usar Devise, pode remover o bloco abaixo.
  if defined?(Devise)
    config.include Devise::Test::ControllerHelpers, type: :controller
    config.include Devise::Test::IntegrationHelpers, type: :request
  end

  # ---------------------------------------------------------------------------
  # DatabaseCleaner
  # ---------------------------------------------------------------------------
  config.before(:suite) do
    DatabaseCleaner.clean_with(:truncation)
  end

  config.before(:each) do
    DatabaseCleaner.strategy = :transaction
    DatabaseCleaner.start
  end

  config.after(:each) do
    DatabaseCleaner.clean
  end
end

Shoulda::Matchers.configure do |shoulda|
  shoulda.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end
