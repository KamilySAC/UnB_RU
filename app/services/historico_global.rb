# consulta do histórico global de acessos do campus (visão do administrador)
# aplica os filtros (restaurante e catraca) e calcula totais e agrupamentos
class HistoricoGlobal
  # motivo que conta como acesso fora do horário (usado na pontualidade)
  MOTIVO_JANELA_EXPIRADA = "Janela Expirada".freeze

  AGRUPAMENTOS = %w[restaurante catraca].freeze

  # uma linha das tabelas agrupadas
  #   acessos: todas as tentativas; passagens: só as liberadas
  #   arrecadacao: soma da tarifa das passagens liberadas
  #   pontualidade: % de acessos que NÃO foram bloqueados por janela expirada (nil se não há acessos)
  Linha = Struct.new(:nome, :acessos, :passagens, :arrecadacao, :pontualidade, keyword_init: true)

  attr_reader :restaurante, :catraca, :agrupar

  # Monta a consulta com os filtros escolhidos.
  #
  # Argumentos:: +restaurante+ (Restaurante ou nil), +catraca+ (Catraca ou nil) e +agrupar+ ("restaurante",
  #              "catraca" ou nil). Catraca de outro restaurante e agrupamento desconhecido são ignorados.
  # Retorno:: o novo HistoricoGlobal.
  # Efeitos colaterais:: nenhum (as consultas ao banco só acontecem quando os métodos abaixo são chamados).
  def initialize(restaurante: nil, catraca: nil, agrupar: nil)
    @restaurante = restaurante
    # catraca de outro restaurante não vale como filtro (não aparece nas opções)
    @catraca = catraca if catraca.nil? || restaurante.nil? || catraca.restaurante_id == restaurante.id
    @agrupar = agrupar.to_s if AGRUPAMENTOS.include?(agrupar.to_s)
  end

  # Acessos da listagem, do mais recente para o mais antigo.
  #
  # Argumentos:: nenhum.
  # Retorno:: ActiveRecord::Relation de Acesso, já com catraca e restaurante carregados.
  # Efeitos colaterais:: nenhum (a consulta roda quando a relação é percorrida).
  def acessos
    escopo.includes(catraca: :restaurante).order(ocorrido_em: :desc)
  end

  # Total de acessos (liberados, bloqueados e cancelados) dentro dos filtros.
  #
  # Argumentos:: nenhum.
  # Retorno:: Integer.
  # Efeitos colaterais:: uma consulta ao banco na primeira chamada (o resultado fica guardado em #totais).
  def total_acessos
    totais.acessos
  end

  # Soma da tarifa dos acessos liberados dentro dos filtros.
  #
  # Argumentos:: nenhum.
  # Retorno:: BigDecimal com duas casas.
  # Efeitos colaterais:: uma consulta ao banco na primeira chamada (o resultado fica guardado em #totais).
  def arrecadacao_bruta
    totais.arrecadacao
  end

  # Informa se os filtros não retornam nenhum acesso.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ se o total de acessos for zero, +false+ caso contrário.
  # Efeitos colaterais:: pode consultar o banco (por meio de #total_acessos).
  def sem_acessos?
    total_acessos.zero?
  end

  # Totais do campus considerando os filtros aplicados.
  #
  # Argumentos:: nenhum.
  # Retorno:: Linha chamada "Total consolidado".
  # Efeitos colaterais:: uma consulta ao banco; o resultado fica guardado em +@totais+.
  def totais
    @totais ||= linha_de("Total consolidado", *escopo.pick(*EXPRESSOES.values))
  end

  # Restaurantes que aparecem como opção do filtro.
  #
  # Argumentos:: nenhum.
  # Retorno:: ActiveRecord::Relation de Restaurante, em ordem alfabética.
  # Efeitos colaterais:: nenhum.
  def restaurantes_disponiveis
    Restaurante.order(:nome)
  end

  # Catracas que aparecem como opção do filtro. Com restaurante selecionado, só as dele.
  #
  # Argumentos:: nenhum.
  # Retorno:: ActiveRecord::Relation de Catraca, em ordem alfabética, com o restaurante carregado.
  # Efeitos colaterais:: nenhum.
  def catracas_disponiveis
    base = restaurante ? restaurante.catracas : Catraca.all
    base.includes(:restaurante).order(:nome)
  end

  # Uma linha por restaurante com acessos, pontualidade e arrecadação.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de Linha (restaurante sem acessos aparece com zeros).
  # Efeitos colaterais:: uma consulta ao banco.
  def linhas_por_restaurante
    dados = agregar("catracas.restaurante_id")
    restaurantes_no_escopo.map do |r|
      linha_de(r.nome, *dados.fetch(r.id, []))
    end
  end

  # Uma linha por catraca com passagens e total debitado.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de Linha, com o nome no formato "Restaurante - Catraca".
  # Efeitos colaterais:: uma consulta ao banco.
  def linhas_por_catraca
    dados = agregar("acessos.catraca_id")
    catracas_no_escopo.map do |c|
      linha_de("#{c.restaurante.nome} - #{c.nome}", *dados.fetch(c.id, []))
    end
  end

  private

  LIBERADO = Acesso.status_acessos.fetch("liberado")

  # expressões SQL fixas (sem dado do usuário): total, passagens, arrecadação e acessos fora da janela
  EXPRESSOES = {
    acessos: "COUNT(*)",
    passagens: "SUM(CASE WHEN acessos.status_acesso = #{LIBERADO} THEN 1 ELSE 0 END)",
    arrecadacao: "SUM(CASE WHEN acessos.status_acesso = #{LIBERADO} THEN acessos.tarifa ELSE 0 END)",
    janela_expirada: "SUM(CASE WHEN LOWER(acessos.motivo_negativa) = '#{MOTIVO_JANELA_EXPIRADA.downcase}' THEN 1 ELSE 0 END)"
  }.transform_values { |sql| Arel.sql(sql) }.freeze

  # Base da consulta: acessos com os filtros de restaurante e catraca aplicados.
  #
  # Argumentos:: nenhum.
  # Retorno:: ActiveRecord::Relation de Acesso.
  # Efeitos colaterais:: nenhum.
  def escopo
    relacao = Acesso.joins(:catraca)
    relacao = relacao.where(catracas: { restaurante_id: restaurante.id }) if restaurante
    relacao = relacao.where(catraca_id: catraca.id) if catraca
    relacao
  end

  # Soma os números de cada grupo no banco, em uma consulta só.
  #
  # Argumentos:: +coluna+ (String fixa com a coluna do agrupamento, nunca dado do usuário).
  # Retorno:: Hash { id do grupo => [acessos, passagens, arrecadação, janela expirada] }.
  # Efeitos colaterais:: uma consulta ao banco.
  def agregar(coluna)
    escopo.group(Arel.sql(coluna)).pluck(Arel.sql(coluna), *EXPRESSOES.values).to_h do |id, *valores|
      [ id, valores ]
    end
  end

  # Restaurantes que entram no agrupamento, respeitando os filtros.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array ou Relation de Restaurante.
  # Efeitos colaterais:: nenhum.
  def restaurantes_no_escopo
    return [ catraca.restaurante ] if catraca
    return [ restaurante ] if restaurante

    Restaurante.order(:nome)
  end

  # Catracas que entram no agrupamento, respeitando os filtros.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array ou Relation de Catraca.
  # Efeitos colaterais:: nenhum.
  def catracas_no_escopo
    return [ catraca ] if catraca

    catracas_disponiveis
  end

  # Monta uma Linha a partir dos números somados no banco.
  #
  # Argumentos:: +nome+ (String), mais acessos, passagens, arrecadação e janela expirada (valores do banco,
  #              todos opcionais e +0+ por padrão).
  # Retorno:: Linha. A pontualidade é +nil+ quando não há acessos.
  # Efeitos colaterais:: nenhum.
  def linha_de(nome, acessos = 0, passagens = 0, arrecadacao = 0, janela_expirada = 0)
    acessos = acessos.to_i
    Linha.new(
      nome: nome,
      acessos: acessos,
      passagens: passagens.to_i,
      arrecadacao: (arrecadacao || 0).to_d.round(2),
      pontualidade: acessos.zero? ? nil : (((acessos - janela_expirada.to_i) * 100.0) / acessos).round(1)
    )
  end
end
