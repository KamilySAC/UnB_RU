# frozen_string_literal: true

FactoryBot.define do
  factory :refeicao do
    association :estudante
    data        { Date.today }
    valor       { 12.50 }
    restaurante { "Restaurante Central" }
  end
end
