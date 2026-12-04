# spec/support/authentication_helpers.rb
# frozen_string_literal: true

# Helpers to authenticate requests in controller specs.
#
# The app stores the logged-in student id in +session[:estudante_id]+
# (see SessionsController#create), so tests only need to set that key.
module AuthenticationHelpers
  # Logs in the given student for the current controller example.
  #
  # @param estudante [Estudante]
  # @return [void]
  def logar_como(estudante)
    session[:estudante_id] = estudante.id
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :controller
end
