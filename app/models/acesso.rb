# Registra uma tentativa de passagem em uma catraca, liberada ou bloqueada.
# Valida os dados do acesso e exige motivo para tentativas bloqueadas.
class Acesso < ApplicationRecord
  belongs_to :catraca

  enum :status_acesso, { liberado: 0, bloqueado: 1, cancelado: 2 }
  enum :status_catraca, { offline: "offline", online: "online" }

  validates :matricula_discente, :turno, :modo_validacao, :status_acesso,
            :status_catraca, :ocorrido_em, presence: true
  validates :tarifa, numericality: { greater_than_or_equal_to: 0 }
  validates :motivo_negativa, presence: true, if: :bloqueado?
  validate :motivo_negativa_ausente_para_acesso_liberado

  private

  def motivo_negativa_ausente_para_acesso_liberado
    return unless liberado? && motivo_negativa.present?

    errors.add(:motivo_negativa, "não pode ser informado para um acesso liberado")
  end
end
