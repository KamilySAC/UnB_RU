# Representa uma operação financeira de adição de créditos (via PIX ou Cartão de crédito)
# vinculada à conta de um estudante no Restaurante Universitário.
class Recarga < ApplicationRecord
  # Accepted payment methods.
  FORMAS = [ "PIX", "Cartão de crédito" ].freeze

  # Possible processing statuses.
  STATUS = [ "Aprovada", "Pendente", "Recusada" ].freeze

  belongs_to :estudante

  validates :valor, numericality: { greater_than: 0 }
  validates :forma, inclusion: { in: FORMAS }
  validates :status, inclusion: { in: STATUS }
  validates :data, presence: true
end
