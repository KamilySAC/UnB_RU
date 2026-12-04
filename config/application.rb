require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module UnBRu
  class Application < Rails::Application
    config.load_defaults 8.1

    config.autoload_lib(ignore: %w[assets tasks])

    # -------------------------------------------------------------------------
    # i18n — locale padrão em português do Brasil
    # -------------------------------------------------------------------------
    config.i18n.default_locale = :"pt-BR"
    config.i18n.available_locales = [ :"pt-BR", :en ]
    config.i18n.fallbacks = true
  end
end
