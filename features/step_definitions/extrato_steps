# frozen_string_literal: true

Então("devo ver a tabela de recargas") do
  expect(page).to have_css("#tabela_recargas")
end

Então("devo ver a tabela de refeições") do
  expect(page).to have_css("#tabela_refeicoes")
end

Então("devo ver o total recarregado {string}") do |valor|
  within("#total") { expect(page).to have_content("Total recarregado: R$ #{valor}") }
end

Então("devo ver o total gasto {string}") do |valor|
  within("#total") { expect(page).to have_content("Total gasto: R$ #{valor}") }
end

Então("devo ver a mensagem {string}") do |msg|
  expect(page).to have_content(msg)
end

Quando("filtro o extrato de {word} de {string} até {string}") do |tipo, inicio, fim|
  path = tipo == "recargas" ? extrato_recargas_path : extrato_refeicoes_path
  visit path
  fill_in "inicio", with: inicio
  fill_in "fim", with: fim
  click_button "Filtrar"
end
