# Cadastro de estudante: GET /cadastro (formulário) e POST /cadastro (criação da conta).
class EstudantesController < ApplicationController
  def new
    @cadastro = CadastroEstudante.new(matricula: "", nome: "", senha: "", confirmacao_senha: "")
  end

  def create
    @cadastro = CadastroEstudante.new(**dados_cadastro)
    return render(:new, status: :unprocessable_content) unless @cadastro.call

    iniciar_sessao_estudante(@cadastro.estudante)
    redirect_to dashboard_path, notice: CadastroEstudante::MSG_SUCESSO
  end

  private

  def dados_cadastro
    dados = cadastro_params
    %i[matricula nome senha confirmacao_senha].index_with { |campo| dados[campo] }
  end

  def cadastro_params
    params.fetch(:estudante, {}).permit(:matricula, :nome, :senha, :confirmacao_senha)
  end
end
