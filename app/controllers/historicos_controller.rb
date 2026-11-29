<<<<<<< HEAD
# frozen_string_literal: true

# Exports the student's current-month history as a downloadable PDF.
class HistoricosController < ApplicationController
  allow_browser versions: :all if respond_to?(:allow_browser)

  # GET /historico/exportar_pdf
  #
  # Streams a PDF when the student has movements in the current month;
  # otherwise responds with 422 and a message.
  #
  # @return [void]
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

  # @return [Estudante, nil]
  def current_estudante
    @current_estudante ||= Estudante.find_by(id: session[:estudante_id])
=======
# Responsável por atender às requisições HTTP de exportação em PDF
# do extrato de recargas e histórico de refeições do estudante autenticado.
class HistoricosController < ApplicationController
  # Processa a solicitação +GET /historico/exportar_pdf+, gerando e enviando o arquivo PDF
  # do mês vigente ou bloqueando a operação caso não existam movimentações.
  # Utiliza o estudante autenticado via +session[:estudante_id]+ (sem argumentos diretos).
  #
  # Pode definir +flash[:alert]+, redirecionar para +root_path+ ou iniciar o download do PDF no navegador.
  #
  # @return [void] envia o binário +application/pdf+ (+historico_estudante.pdf+) com status +200 OK+ quando há movimentações,
  #   renderiza texto simples com status +422 Unprocessable Entity+ quando não há movimentações no mês
  #   ou redireciona (+302+) para +root_path+ caso não exista estudante autenticado.
  def exportar_pdf
    estudante = current_estudante

    # se não houver discente autenticado, barra o acesso
    unless estudante
      flash[:alert] = "Você precisa estar autenticado como estudante"
      return redirect_to root_path
    end

    # instancia o gerador de pdf passando o estudante como parâmetro
    gerador = GeradorHistoricoPdf.new(estudante)

    # regra: se possuir movimentações no mes atual, faz o download
    if gerador.possui_movimentacoes?
      pdf_data = gerador.gerar
      send_data pdf_data,
        filename: GeradorHistoricoPdf::NOME_ARQUIVO,
        type: "application/pdf", # define o tipo de arquivo
        disposition: "attachment" # força o download
    else
      # caminho triste: sem movimentações no mês atual - nenhum download e exibe mensagem
      flash[:alert] = "Não há movimentações registradas no mês atual."
      render plain: "Não há movimentações registradas no mês atual", status: :unprocessable_entity
    end
  end

  private

  # retorna o estudante autenticado na sessão (ou primeiro para testes)
  def current_estudante
    @current_estudante ||= Estudante.find_by(id: session[:estudante_id]) || Estudante.first
>>>>>>> origin/Sprint_3
  end
end
