# Formatação dos valores exibidos no histórico global.
module HistoricoGlobalHelper
  # Formata um valor em reais, no padrão brasileiro (R$ 1.234,50).
  #
  # Argumentos:: +valor+ (Numeric ou BigDecimal).
  # Retorno:: String formatada, por exemplo "R$ 1.234,50".
  # Efeitos colaterais:: nenhum.
  def formatar_real(valor)
    number_to_currency(valor, unit: "R$ ", separator: ",", delimiter: ".", format: "%u%n")
  end

  # Formata a pontualidade como porcentagem com uma casa decimal (87,5%).
  #
  # Argumentos:: +valor+ (Numeric ou +nil+ quando não há acessos).
  # Retorno:: String como "87,5%", ou "—" quando +valor+ é +nil+.
  # Efeitos colaterais:: nenhum.
  def formatar_pontualidade(valor)
    return "—" if valor.nil?

    number_to_percentage(valor, precision: 1, separator: ",")
  end

  # Tarifa que entra na tela: só passagem liberada cobra; bloqueado e cancelado aparecem como R$ 0,00.
  #
  # Argumentos:: +acesso+ (Acesso).
  # Retorno:: a tarifa do acesso se estiver liberado, ou +0+ caso contrário.
  # Efeitos colaterais:: nenhum.
  def tarifa_cobrada(acesso)
    acesso.liberado? ? acesso.tarifa : 0
  end
end
