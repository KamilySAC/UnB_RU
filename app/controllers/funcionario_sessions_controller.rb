# Login e logout do funcionário (fiscal ou administrador).
class FuncionarioSessionsController < ApplicationController
  # limita tentativas de login (dificulta força bruta)
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to login_funcionario_path, alert: "Muitas tentativas. Aguarde alguns minutos." }

  # Mostra a tela "Autenticação do Operador".
  #
  # Rota:: GET /funcionario/login
  # Argumentos:: nenhum.
  # Retorno:: renderiza a view +new+; se já houver funcionário logado, redireciona para a Configuração de Ponto.
  # Efeitos colaterais:: nenhum no banco; define +@identificador+ e +@erros+ para a view.
  def new
    return redirect_to(configuracao_ponto_path) if funcionario_autenticado?

    @identificador = ""
    @erros = []
  end

  # Autentica o funcionário.
  #
  # Rota:: POST /funcionario/login
  # Argumentos:: +params[:identificador]+ (matrícula SIAPE ou usuário) e +params[:senha]+.
  # Retorno:: com credenciais válidas, redireciona para a Configuração de Ponto. Com campo vazio ou
  #           credenciais inválidas, renderiza +new+ com status 422 e a lista de erros.
  # Efeitos colaterais:: em caso de sucesso, troca a sessão e grava +session[:funcionario_id]+.
  def create
    @identificador = params[:identificador].to_s.strip
    senha = params[:senha].to_s
    @erros = erros_de_preenchimento(senha)
    return render_erros if @erros.any?

    funcionario = Funcionario.autenticar(@identificador, senha)
    return concluir_login(funcionario) if funcionario

    # mesma mensagem para identificador inexistente e senha errada
    @erros << "Credenciais inválidas."
    render_erros
  end

  # Encerra a sessão do funcionário.
  #
  # Rota:: DELETE /funcionario/logout
  # Argumentos:: nenhum.
  # Retorno:: redireciona para a tela de login com a mensagem "Sessão encerrada.".
  # Efeitos colaterais:: apaga a sessão (reset_session).
  def destroy
    encerrar_sessao
    redirect_to login_funcionario_path, notice: "Sessão encerrada.", status: :see_other
  end

  private

  # Confere se os campos obrigatórios foram preenchidos.
  #
  # Argumentos:: +senha+ (String). O identificador vem de +@identificador+.
  # Retorno:: Array de mensagens de erro (vazio quando está tudo preenchido).
  # Efeitos colaterais:: nenhum.
  def erros_de_preenchimento(senha)
    erros = []
    erros << "A matrícula ou usuário é obrigatório." if @identificador.empty?
    erros << "A senha é obrigatória." if senha.empty?
    erros
  end

  # Inicia a sessão do funcionário autenticado e segue para a Configuração de Ponto.
  #
  # Argumentos:: +funcionario+ (Funcionario já autenticado).
  # Retorno:: o resultado do redirecionamento.
  # Efeitos colaterais:: troca a sessão e grava o id do funcionário nela.
  def concluir_login(funcionario)
    iniciar_sessao(funcionario)
    redirect_to configuracao_ponto_path
  end

  # Reexibe o formulário de login com os erros.
  #
  # Argumentos:: nenhum (usa +@erros+).
  # Retorno:: renderiza +new+ com status 422.
  # Efeitos colaterais:: nenhum.
  def render_erros
    render :new, status: :unprocessable_content
  end
end
