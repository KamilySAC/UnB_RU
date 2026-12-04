# Cadastro de estudante: GET /cadastro (formulário) e POST /cadastro (criação da conta).
class EstudantesController < ApplicationController
  # GET /cadastro: exibe o formulário vazio.
  #
  # Argumentos:: nenhum.
  # Retorno:: o CadastroEstudante vazio atribuído a <tt>@cadastro</tt>.
  # Efeitos colaterais:: nenhum no banco; a tela de cadastro é renderizada.
  def new
    @cadastro = CadastroEstudante.new(matricula: "", nome: "", senha: "", confirmacao_senha: "")
  end

  # POST /cadastro: cria a conta do estudante.
  #
  # Argumentos:: nenhum direto; usa <tt>params[:estudante]</tt>.
  # Retorno:: sem valor relevante; há duas respostas possíveis (redirecionamento ou erro 422).
  # Efeitos colaterais:: em caso de sucesso, grava o estudante no banco, inicia a sessão e
  #                      redireciona para o dashboard; em caso de erro, reexibe o formulário.
  def create
    @cadastro = CadastroEstudante.new(**dados_cadastro)
    return render(:new, status: :unprocessable_content) unless @cadastro.call

    iniciar_sessao_estudante(@cadastro.estudante)
    redirect_to dashboard_path, notice: CadastroEstudante::MSG_SUCESSO
  end

  private

  # Monta os argumentos esperados por CadastroEstudante.
  #
  # Argumentos:: nenhum.
  # Retorno:: Hash com +matricula+, +nome+, +senha+ e +confirmacao_senha+
  #           (valores +nil+ quando não enviados).
  # Efeitos colaterais:: nenhum.
  def dados_cadastro
    dados = cadastro_params
    %i[matricula nome senha confirmacao_senha].index_with { |campo| dados[campo] }
  end

  # Filtra os parâmetros permitidos do formulário.
  #
  # Argumentos:: nenhum.
  # Retorno:: ActionController::Parameters só com os campos permitidos (vazio se nada for enviado).
  # Efeitos colaterais:: nenhum.
  def cadastro_params
    params.fetch(:estudante, {}).permit(:matricula, :nome, :senha, :confirmacao_senha)
  end
end
