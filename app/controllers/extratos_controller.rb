#  frozen_string_literal: true

# Provides read-only views over a student's history: recharges and meals,
# with optional date filtering and totals.
#
# Totals for recharges consider **only approved** recargas (see
# {Recarga::STATUS_CREDITADO}), so pending/failed PIX attempts never inflate
# the extract.
class ExtratosController < ApplicationController
  before_action :require_estudante!

  # @return [void]
  def recargas
    @recargas = filtrar(current_estudante.recargas.aprovadas)
    @total    = total_de(@recargas)
  end

  # @return [void]
  def refeicoes
    @refeicoes = filtrar(current_estudante.refeicoes)
    @total     = total_de(@refeicoes)
  end

  # @return [void]
  def detalhe_recarga
    # Scoped through current_estudante to prevent IDOR.
    @recarga = current_estudante.recargas.aprovadas.find(params[:id])
  end

  # Renders the tabbed spending panel (recargas / refeições).
  #
  # @return [void]
  def painel
    @aba             = aba_param
    @recargas        = current_estudante.recargas.aprovadas.order(:data)
    @refeicoes       = current_estudante.refeicoes.order(:data)
    @total_recargas  = total_de(@recargas)
    @total_refeicoes = total_de(@refeicoes)
  end

  private

  # Allowed tabs for the panel; anything else falls back to "recargas".
  ABAS = %w[recargas refeicoes].freeze

  # @return [String] requested tab, sanitized to {ABAS}
  def aba_param
    aba = params[:aba].to_s
    ABAS.include?(aba) ? aba : "recargas"
  end

  # @param scope [ActiveRecord::Relation]
  # @return [ActiveRecord::Relation] filtered by +params[:inicio]+ / +params[:fim]+
  def filtrar(scope)
    scope = scope.order(:data)
    ini = parse_date(params[:inicio])
    fim = parse_date(params[:fim])
    scope = scope.where("data >= ?", ini) if ini
    scope = scope.where("data <= ?", fim) if fim
    scope
  end

  # @param scope [ActiveRecord::Relation]
  # @return [Float] sum of +valor+ rounded to 2 decimals
  def total_de(scope)
    scope.sum(&:valor).round(2)
  end

  # @param str [String, nil] date in "dd/mm/yyyy"
  # @return [Date, nil] parsed date or nil when blank/invalid
  def parse_date(str)
    return nil if str.blank?

    Date.strptime(str, "%d/%m/%Y")
  rescue ArgumentError
    nil
  end
end
