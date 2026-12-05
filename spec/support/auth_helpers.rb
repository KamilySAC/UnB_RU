# frozen_string_literal: true

# Helper de autenticação para os specs.
#
# AJUSTE os pontos marcados com [AJUSTAR] conforme o mecanismo real de login
# do projeto (nome da chave de sessão, rota de login, parâmetros, etc.).
module AuthHelpers
  # Controller specs: escreve direto na sessão.
  # Request specs: faz o POST de login real (a sessão não é acessível
  # diretamente no request spec).
  def sign_in(estudante)
    if respond_to?(:session)
      # [AJUSTAR] chave usada pelo ApplicationController (current_estudante).
      session[:estudante_id] = estudante.id
    else
      # [AJUSTAR] rota e parâmetros do login.
      post login_path, params: {
        matricula: estudante.matricula,
        senha: "senha123" # [AJUSTAR] ou use um atributo conhecido do factory
      }
    end
  end

  def sign_out
    if respond_to?(:session)
      session.delete(:estudante_id)
    else
      delete logout_path
    end
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :controller
  config.include AuthHelpers, type: :request
end
