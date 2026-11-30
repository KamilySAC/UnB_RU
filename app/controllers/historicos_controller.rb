# frozen_string_literal: true

# Responsável por atender às requisições HTTP de exportação em PDF
# do extrato de recargas e histórico de refeições do estudante autenticado.
#
# Exports the student's current-month history as a downloadable PDF.
class HistoricosController < ApplicationController
  allow_browser versions: :all if respond_to?(:allow_browser)

  # GET /historico/exportar_pdf
  #
  # Processa +GET /historico/exportar_pdf+, gerando e enviando o arquivo PDF
  # do mês vigente, ou bloqueando a operação caso não existam movimentações.
  #
  # Utiliza o estudante autenticado via +session[:estudante_id]+.
  # Pode definir +flash[:alert]+, redirecionar para +root_path+ ou iniciar o
  # download do PDF no navegador.
  #
  # @return [void] envia o binário +application/pdf+ (+historico_estudante.pdf+)
  #   com status +200 OK+ quando há movimentações; renderiza texto simples com
  #   status +422 Unprocessable Entity+ quando não há movimentações no mês; ou
  #   redireciona (+302+) para +root_path+ caso não exista estudante autenticado.
  def exportar_pdf
    estudante = current_estudante
    return redirect_to(root_path, alert: t(".not_authenticated")) unless estudante

    gerador = GeradorHistoricoPdf.new(estudante)
    return render_no_movements unless gerador.possui_movimentacoes?

    send_data gerador.gerar,
              filename: GeradorHistoricoPdf::NOME_ARQUIVO,
              type: "application/pdf",
              disposition: "attachment"
  end

  private

  # @return [void]
  def render_no_movements
    msg = t(".no_movements")
    flash[:alert] = msg
    render plain: msg, status: :unprocessable_entity
  end

  # Retorna o estudante autenticado na sessão.
  #
  # @return [Estudante, nil]
  def current_estudante
    @current_estudante ||= Estudante.find_by(id: session[:estudante_id])
  end
end
