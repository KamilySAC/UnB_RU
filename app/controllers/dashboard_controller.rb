# Página inicial do estudante logado, com saldo, grupo tarifário e cardápio.
class DashboardController < ApplicationController
  before_action :require_estudante!

  # GET /dashboard: exibe a página inicial do estudante.
  #
  # Argumentos:: nenhum.
  # Retorno:: sem valor relevante; prepara <tt>@estudante</tt> e <tt>@cardapio</tt> para a tela.
  # Efeitos colaterais:: não altera o banco; sem login, o filtro redireciona para a tela de login.
  def show
    @estudante = current_estudante
    @cardapio = CardapioAtual.new
  end
end
