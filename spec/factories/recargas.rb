# frozen_string_literal: true

FactoryBot.define do
  factory :recarga do
    association :estudante
    valor  { 50.0 }
    forma  { "PIX" }
    status { "Aprovada" }
    data   { Date.today }

    trait :pendente do
      status { "Pendente" }
    end

    trait :recusada do
      status { "Recusada" }
    end

    trait :cartao do
      forma { "Cartão de crédito" }
    end
  end
end
