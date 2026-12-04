# Login e logout do estudante com matrícula e senha (as mesmas informadas em /cadastro).
class SessionsController < ApplicationController
  # Mensagem exibida quando a matrícula ou a senha não conferem.
  MSG_CREDENCIAIS_INVALIDAS = "Matrícula ou senha inválidas".freeze

  # GET /login: exibe o formulário de login.
  #
  # Argumentos:: nenhum.
  # Retorno:: sem valor relevante; renderiza o formulário ou redireciona.
  # Efeitos colaterais:: redireciona para o dashboard se o estudante já estiver logado.
  def new
    redirect_to dashboard_path if estudante_logado?
  end

  # POST /login: autentica o estudante.
  #
  # Argumentos:: nenhum direto; usa <tt>params[:matricula]</tt> e <tt>params[:senha]</tt>.
  # Retorno:: sem valor relevante; há duas respostas possíveis (redirecionamento ou erro 422).
  # Efeitos colaterais:: com credenciais válidas, inicia a sessão e redireciona para o dashboard;
  #                      caso contrário, reexibe o login com aviso. Não altera o banco.
  def create
    estudante = autenticar_estudante
    return recusar_login unless estudante

    iniciar_sessao_estudante(estudante)
    redirect_to dashboard_path
  end

  # DELETE /logout: encerra a sessão.
  #
  # Argumentos:: nenhum.
  # Retorno:: sem valor relevante.
  # Efeitos colaterais:: apaga a sessão e redireciona para o login.
  def destroy
    reset_session
    redirect_to login_path
  end

  private

  # Confere a matrícula e a senha enviadas no formulário.
  #
  # Argumentos:: nenhum direto; usa <tt>params[:matricula]</tt> e <tt>params[:senha]</tt>.
  # Retorno:: o Estudante, se as credenciais conferirem; +nil+ se a matrícula não existir,
  #           a conta não tiver senha ou a senha estiver errada.
  # Efeitos colaterais:: apenas consulta o banco.
  def autenticar_estudante
    estudante = Estudante.find_by(matricula: params[:matricula].to_s.strip)
    return unless estudante&.password_digest.present?

    estudante.authenticate(params[:senha].to_s) || nil
  end

  # Responde a uma tentativa de login inválida.
  #
  # Argumentos:: nenhum.
  # Retorno:: sem valor relevante.
  # Efeitos colaterais:: define <tt>flash.now[:alert]</tt> e renderiza o login com status 422.
  def recusar_login
    flash.now[:alert] = MSG_CREDENCIAIS_INVALIDAS
    render :new, status: :unprocessable_content
  end
end
