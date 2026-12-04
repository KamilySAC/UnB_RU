# Login do estudante com matrícula e senha (as mesmas informadas em /cadastro).
class SessionsController < ApplicationController
  MSG_CREDENCIAIS_INVALIDAS = "Matrícula ou senha inválidas".freeze

  def new
    redirect_to dashboard_path if estudante_logado?
  end

  def create
    estudante = autenticar_estudante
    return recusar_login unless estudante

    iniciar_sessao_estudante(estudante)
    redirect_to dashboard_path
  end

  def destroy
    reset_session
    redirect_to login_path
  end

  private

  def autenticar_estudante
    estudante = Estudante.find_by(matricula: params[:matricula].to_s.strip)
    return unless estudante&.password_digest.present?

    estudante.authenticate(params[:senha].to_s) || nil
  end

  def recusar_login
    flash.now[:alert] = MSG_CREDENCIAIS_INVALIDAS
    render :new, status: :unprocessable_content
  end

end
