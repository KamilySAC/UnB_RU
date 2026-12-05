# Histórico global de acessos do campus. Só administrador acessa.
class HistoricoGlobalController < ApplicationController
  before_action :exigir_administrador

  # Mostra o histórico de acessos de todo o campus, com filtros e agrupamento.
  #
  # Rota:: GET /historico-global?restaurante_id=&catraca_id=&agrupar=restaurante|catraca
  # Argumentos:: lê +params[:restaurante_id]+, +params[:catraca_id]+ e +params[:agrupar]+ (todos opcionais).
  # Retorno:: renderiza a view +index+ com +@historico+ (HistoricoGlobal), ou responde 400 (bad request)
  #           quando o restaurante/catraca não existe ou o agrupamento é desconhecido.
  # Efeitos colaterais:: só leitura no banco; não altera nada.
  def index
    restaurante = buscar(Restaurante, params[:restaurante_id])
    catraca = buscar(Catraca, params[:catraca_id])
    return head :bad_request if parametros_invalidos?(restaurante, catraca)

    @historico = HistoricoGlobal.new(restaurante: restaurante, catraca: catraca, agrupar: params[:agrupar])
  end

  private

  # Procura o registro de um filtro pelo id.
  #
  # Argumentos:: +modelo+ (Restaurante ou Catraca) e +id+ (String ou nil).
  # Retorno:: +nil+ se o filtro não foi enviado, o registro se existir, ou +:invalido+ se o id não existe.
  # Efeitos colaterais:: uma consulta ao banco.
  def buscar(modelo, id)
    return nil if id.blank?

    modelo.find_by(id: id.to_s) || :invalido
  end

  # Diz se algum filtro enviado é inválido.
  #
  # Argumentos:: +restaurante+ e +catraca+ (resultados de #buscar).
  # Retorno:: +true+ se algum for +:invalido+ ou se o agrupamento for desconhecido; +false+ caso contrário.
  # Efeitos colaterais:: nenhum.
  def parametros_invalidos?(restaurante, catraca)
    restaurante == :invalido || catraca == :invalido || agrupamento_invalido?
  end

  # Diz se o agrupamento enviado não é um dos aceitos.
  #
  # Argumentos:: nenhum (lê +params[:agrupar]+).
  # Retorno:: +true+ se foi enviado e não está em HistoricoGlobal::AGRUPAMENTOS; +false+ caso contrário.
  # Efeitos colaterais:: nenhum.
  def agrupamento_invalido?
    params[:agrupar].present? && !HistoricoGlobal::AGRUPAMENTOS.include?(params[:agrupar].to_s)
  end
end
