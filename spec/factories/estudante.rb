# frozen_string_literal: true

FactoryBot.define do
  factory :estudante do
    nome      { "Estudante Teste" }
    matricula { SecureRandom.hex(4).upcase } # 8 chars, única por padrão
    curso     { "Engenharia" }
    turno     { "Diurno" }
    campus    { "Darcy Ribeiro" }
    grupo     { "Grupo II" }
    saldo     { 0.0 }

    # has_secure_password (bcrypt) — o model expõe password= virtualmente
    password { "senha123" }
  end
end
