# Cardápio da refeição atual, lido de um arquivo JSON.
class CardapioAtual
  # Aviso exibido quando não há cardápio.
  MSG_INDISPONIVEL = "Cardápio indisponível para a refeição atual.".freeze

  # Fuso usado para decidir o dia e o turno.
  FUSO = "Brasilia".freeze
  # Nome usado quando não há restaurante cadastrado.
  NOME_RESTAURANTE_PADRAO = "RU Darcy Ribeiro".freeze

  # chave usada no wday do Ruby (0 = domingo) -> chave usada no cardapio.json
  DIAS = %w[domingo segunda-feira terca-feira quarta-feira quinta-feira sexta-feira sabado].freeze

  # horário de funcionamento de cada turno (início inclusive, fim exclusive)
  TURNOS = {
    "cafe_da_manha" => { nome: "Café da manhã", inicio: "07:00", fim: "09:00" },
    "almoco" => { nome: "Almoço", inicio: "11:00", fim: "14:30" },
    "jantar" => { nome: "Jantar", inicio: "17:30", fim: "19:30" }
  }.freeze

  # chave da opção no cardapio.json -> nome exibido
  OPCOES = {
    "padrao" => "Padrão",
    "ovolactovegetariano" => "Ovolactovegetariano",
    "vegetariano_estrito" => "Vegetariano estrito"
  }.freeze

  # Arquivo de cardápio usado por padrão.
  ARQUIVO_PADRAO = Rails.root.join("cardapio.json")

  # uma opção de cardápio pronta para exibir; campos sem valor ficam nil
  Opcao = Struct.new(:nome, :prato_principal, :guarnicao, :salada, :sobremesa, :bebida, keyword_init: true)

  # uma refeição do dia (café, almoço ou jantar) pronta para exibir
  Turno = Struct.new(:chave, :nome, :horario, :atual, :opcoes, :acompanhamentos, keyword_init: true) do
    # Informa se há cardápio cadastrado para esta refeição.
    #
    # Argumentos:: nenhum.
    # Retorno:: +true+ ou +false+.
    # Efeitos colaterais:: nenhum.
    def disponivel?
      opcoes.any?
    end

    # Informa se esta é a refeição em andamento.
    #
    # Argumentos:: nenhum.
    # Retorno:: +true+ ou +false+.
    # Efeitos colaterais:: nenhum.
    def atual?
      atual
    end
  end

  class << self
    # permite trocar o arquivo (usado nos testes)
    attr_writer :arquivo

    # Caminho do arquivo de cardápio em uso.
    #
    # Argumentos:: nenhum.
    # Retorno:: o arquivo definido com +arquivo=+ ou ARQUIVO_PADRAO.
    # Efeitos colaterais:: nenhum.
    def arquivo
      @arquivo || ARQUIVO_PADRAO
    end
  end

  # Instante usado para montar o cardápio, no fuso de Brasília.
  attr_reader :agora

  # Prepara o cardápio para um instante.
  #
  # Argumentos:: +agora+ (Time), por padrão o horário atual.
  # Retorno:: uma nova instância de CardapioAtual.
  # Efeitos colaterais:: nenhum; converte o horário para o fuso de Brasília.
  def initialize(agora: Time.current)
    @agora = agora.in_time_zone(FUSO)
  end

  # Lista as três refeições do dia, na ordem café, almoço e jantar.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de Turno; o que está em andamento tem <tt>atual?</tt> verdadeiro.
  # Efeitos colaterais:: lê o arquivo de cardápio e guarda o resultado na instância.
  def turnos
    @turnos ||= TURNOS.map do |chave, turno|
      Turno.new(
        chave: chave,
        nome: turno[:nome],
        horario: horario_de(turno),
        atual: chave == turno_atual,
        opcoes: opcoes_de(chave),
        acompanhamentos: acompanhamentos_de(chave)
      )
    end
  end

  # Informa se há cardápio para o turno em andamento.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+ (inclusive fora do horário).
  # Efeitos colaterais:: pode ler o arquivo de cardápio.
  def disponivel?
    dados_do_turno(turno_atual).present?
  end

  # Nome do turno em andamento.
  #
  # Argumentos:: nenhum.
  # Retorno:: String, ou +nil+ fora do horário de funcionamento.
  # Efeitos colaterais:: nenhum.
  def turno_nome
    TURNOS.dig(turno_atual, :nome)
  end

  # Horário do turno em andamento.
  #
  # Argumentos:: nenhum.
  # Retorno:: String como "11:00 às 14:30", ou +nil+ fora do horário.
  # Efeitos colaterais:: nenhum.
  def horario
    turno = TURNOS[turno_atual]
    horario_de(turno) if turno
  end

  # Nome do restaurante exibido na tela.
  #
  # Argumentos:: nenhum.
  # Retorno:: o primeiro restaurante em ordem alfabética, ou NOME_RESTAURANTE_PADRAO se não houver.
  # Efeitos colaterais:: apenas consulta o banco.
  def restaurante_nome
    Restaurante.order(:nome).first&.nome || NOME_RESTAURANTE_PADRAO
  end

  # Opções da refeição em andamento.
  #
  # Argumentos:: nenhum.
  # Retorno:: Array de Opcao; vazio se não houver cardápio.
  # Efeitos colaterais:: pode ler o arquivo de cardápio.
  def opcoes
    opcoes_de(turno_atual)
  end

  # Acompanhamentos da refeição em andamento.
  #
  # Argumentos:: nenhum.
  # Retorno:: String, ou +nil+ se não houver.
  # Efeitos colaterais:: pode ler o arquivo de cardápio.
  def acompanhamentos
    acompanhamentos_de(turno_atual)
  end

  private

  # Descobre o turno em andamento no horário de Brasília (início incluído, fim excluído).
  #
  # Argumentos:: nenhum.
  # Retorno:: a chave do turno (String), ou +nil+ fora do horário.
  # Efeitos colaterais:: nenhum.
  def turno_atual
    hora = agora.strftime("%H:%M")
    TURNOS.find { |_, turno| hora >= turno[:inicio] && hora < turno[:fim] }&.first
  end

  # Formata o horário de um turno.
  #
  # Argumentos:: +turno+ (Hash com +:inicio+ e +:fim+).
  # Retorno:: String.
  # Efeitos colaterais:: nenhum.
  def horario_de(turno)
    "#{turno[:inicio]} às #{turno[:fim]}"
  end

  # Busca os dados do dia para um turno.
  #
  # Argumentos:: +chave+ (String ou +nil+) do turno.
  # Retorno:: Hash com os dados, ou +nil+ se não houver.
  # Efeitos colaterais:: pode ler o arquivo; guarda o resultado na instância.
  def dados_do_turno(chave)
    @dados_dos_turnos ||= {}
    return @dados_dos_turnos[chave] if @dados_dos_turnos.key?(chave)

    dados = chave && cardapio_completo.dig(DIAS[agora.wday], chave)
    @dados_dos_turnos[chave] = dados.is_a?(Hash) ? dados : nil
  end

  # Lê o cardápio da semana.
  #
  # Argumentos:: nenhum.
  # Retorno:: Hash do arquivo; vazio se ele não existir, for inválido ou não contiver um objeto.
  # Efeitos colaterais:: lê o arquivo uma vez por instância.
  def cardapio_completo
    @cardapio_completo ||= begin
      conteudo = JSON.parse(File.read(self.class.arquivo))
      conteudo.is_a?(Hash) ? conteudo : {}
    rescue Errno::ENOENT, JSON::ParserError
      {}
    end
  end

  # Monta as três opções de um turno.
  #
  # Argumentos:: +turno+ (String ou +nil+).
  # Retorno:: Array de Opcao; vazio se não houver dados.
  # Efeitos colaterais:: pode ler o arquivo de cardápio.
  def opcoes_de(turno)
    return [] if dados_do_turno(turno).blank?

    OPCOES.map { |chave, nome| montar_opcao(turno, chave, nome) }
  end

  # Junta os acompanhamentos de um turno.
  #
  # Argumentos:: +turno+ (String ou +nil+).
  # Retorno:: String, ou +nil+ se não houver.
  # Efeitos colaterais:: pode ler o arquivo de cardápio.
  def acompanhamentos_de(turno)
    dados = dados_do_turno(turno)
    Array(dados && dados["acompanhamentos"]).join(" e ").presence
  end

  # Monta uma opção conforme o tipo de refeição.
  #
  # Argumentos:: +turno+, +chave+ da opção e +nome+ exibido (String).
  # Retorno:: Opcao.
  # Efeitos colaterais:: nenhum. Usa os dados já carregados ou lê o arquivo.
  def montar_opcao(turno, chave, nome)
    dados = dados_do_turno(turno)

    if turno == "cafe_da_manha"
      opcao_do_cafe(dados, chave, nome)
    else
      opcao_de_refeicao(dados, chave, nome)
    end
  end

  # Monta uma opção de almoço ou jantar.
  #
  # Argumentos:: +dados+ (Hash do turno), +chave+ e +nome+ (String).
  # Retorno:: Opcao; sem guarnição, usa sopa e torrada.
  # Efeitos colaterais:: nenhum.
  def opcao_de_refeicao(dados, chave, nome)
    Opcao.new(
      nome: nome,
      prato_principal: dados["prato_principal_#{chave}"],
      guarnicao: dados["guarnicao"] || juntar([ dados["sopa"], dados["torrada"] ]),
      salada: juntar([ dados["salada_1"], dados["salada_2"] ]),
      sobremesa: dados["sobremesa"],
      bebida: dados["bebida"]
    )
  end

  # Monta uma opção do café da manhã.
  #
  # Argumentos:: +dados+ (Hash do turno), +chave+ e +nome+ (String).
  # Retorno:: Opcao sem salada.
  # Efeitos colaterais:: nenhum.
  def opcao_do_cafe(dados, chave, nome)
    Opcao.new(
      nome: nome,
      prato_principal: dados["complemento_#{chave}"],
      guarnicao: guarnicao_do_cafe(dados),
      salada: nil,
      sobremesa: dados["fruta"],
      bebida: juntar(Array(dados["bebidas"]))
    )
  end

  # Monta o texto dos pães, da gordura e do item extra.
  #
  # Argumentos:: +dados+ (Hash do café).
  # Retorno:: String, ou +nil+ se não houver nada.
  # Efeitos colaterais:: nenhum.
  def guarnicao_do_cafe(dados)
    paes = juntar(Array(dados["panificacao"]), ", ")
    paes_com_gordura = [ paes, dados["gordura"] ].compact_blank.join(" com ")
    juntar([ paes_com_gordura, dados["opcao_extra"] ])
  end

  # Une os textos preenchidos.
  #
  # Argumentos:: +itens+ (Array) e +separador+ (String).
  # Retorno:: String, ou +nil+ se todos estiverem vazios.
  # Efeitos colaterais:: nenhum.
  def juntar(itens, separador = " e ")
    itens.compact_blank.join(separador).presence
  end
end
