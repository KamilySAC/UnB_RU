# Controller base da aplicação. Reúne a autenticação do estudante, usada pelos demais controllers.
class ApplicationController < ActionController::Base
  helper_method :current_estudante, :estudante_logado?

  include Autenticacao
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  # Inicia uma sessão nova para o estudante.
  #
  # Argumentos:: +estudante+ (Estudante) já autenticado ou recém-cadastrado.
  # Retorno:: o id do estudante gravado na sessão.
  # Efeitos colaterais:: apaga a sessão anterior e grava +session[:estudante_id]+.
  def iniciar_sessao_estudante(estudante)
    reset_session
    session[:estudante_id] = estudante.id
  end

  # Busca o estudante autenticado na sessão.
  #
  # Argumentos:: nenhum.
  # Retorno:: o Estudante logado, ou +nil+ quando ninguém está logado.
  # Efeitos colaterais:: consulta o banco e guarda o resultado até o fim da requisição.
  def current_estudante
    return @current_estudante if defined?(@current_estudante)

    @current_estudante = Estudante.find_by(id: session[:estudante_id])
  end

  # Informa se há um estudante logado.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ se houver estudante logado, +false+ caso contrário.
  # Efeitos colaterais:: pode consultar o banco (por meio de current_estudante).
  def estudante_logado?
    current_estudante.present?
  end

  # Protege páginas que exigem estudante logado.
  #
  # Argumentos:: nenhum.
  # Retorno:: +nil+ quando há estudante logado; caso contrário, o resultado do redirecionamento.
  # Efeitos colaterais:: sem login, redireciona para a tela de login com um alerta.
  def require_estudante!
    redirect_to login_path, alert: "Faça login primeiro" unless estudante_logado?
  end
end
