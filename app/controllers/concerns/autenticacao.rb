# Controla a sessão do funcionário (fiscal ou administrador).
module Autenticacao
  extend ActiveSupport::Concern

  included do
    helper_method :funcionario_atual, :funcionario_autenticado?
  end

  private

  # Busca o funcionário da sessão.
  #
  # Argumentos:: nenhum (lê +session[:funcionario_id]+).
  # Retorno:: o Funcionario logado, ou +nil+ se ninguém estiver autenticado.
  # Efeitos colaterais:: consulta o banco uma vez e guarda o resultado até o fim da requisição.
  def funcionario_atual
    return @funcionario_atual if defined?(@funcionario_atual)

    @funcionario_atual = Funcionario.find_by(id: session[:funcionario_id])
  end

  # Informa se há funcionário logado.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ se houver funcionário logado, +false+ caso contrário.
  # Efeitos colaterais:: pode consultar o banco (por meio de #funcionario_atual).
  def funcionario_autenticado?
    funcionario_atual.present?
  end

  # before_action: só deixa passar quem está autenticado.
  #
  # Argumentos:: nenhum.
  # Retorno:: +nil+ se estiver autenticado; senão, o resultado do redirecionamento.
  # Efeitos colaterais:: sem login, redireciona para o login com o alerta "Faça login para continuar.".
  def exigir_login
    return if funcionario_autenticado?

    redirect_to login_funcionario_path, alert: "Faça login para continuar."
  end

  # before_action: só deixa passar o administrador (usado no histórico global).
  #
  # Argumentos:: nenhum.
  # Retorno:: +nil+ se for administrador; senão, o resultado do redirecionamento.
  # Efeitos colaterais:: sem login, redireciona para o login; fiscal é redirecionado para o histórico local
  #                      com um alerta de falta de permissão.
  def exigir_administrador
    exigir_login
    return if performed?
    return if funcionario_atual.administrador?

    redirect_to historico_local_path, alert: "Você não tem permissão para acessar esta tela."
  end

  # Inicia uma sessão nova para o funcionário.
  #
  # Argumentos:: +funcionario+ (Funcionario já autenticado).
  # Retorno:: o funcionário gravado em +@funcionario_atual+.
  # Efeitos colaterais:: apaga a sessão anterior (evita fixação de sessão) e grava +session[:funcionario_id]+.
  def iniciar_sessao(funcionario)
    reset_session
    session[:funcionario_id] = funcionario.id
    @funcionario_atual = funcionario
  end

  # Encerra a sessão do funcionário.
  #
  # Argumentos:: nenhum.
  # Retorno:: +nil+.
  # Efeitos colaterais:: apaga a sessão e esquece o funcionário em memória.
  def encerrar_sessao
    reset_session
    @funcionario_atual = nil
  end
end
