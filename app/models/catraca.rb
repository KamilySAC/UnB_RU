# Representa uma catraca associada a um restaurante.
# Valida nome, piso e estado operacional; impede a remoção se houver acessos.
class Catraca < ApplicationRecord
  belongs_to :restaurante
  has_many :acessos, dependent: :restrict_with_error

  enum :status, { offline: 0, online: 1 }

  validates :nome, presence: true, uniqueness: { scope: :restaurante_id }
  validates :piso, numericality: { only_integer: true, greater_than: 0 }
  validate  :piso_existe_no_restaurante

  private

  def piso_existe_no_restaurante
    return if piso.blank? || restaurante.blank? || restaurante.total_pisos.blank?
    return if piso <= restaurante.total_pisos

    errors.add(:piso, "deve estar dentro do total de pisos do restaurante")
  end
end
