# frozen_string_literal: true

# A top-up (recarga) made by a student via PIX or credit card.
#
# Each recarga belongs to a student and must have a positive value,
# a valid payment form, a valid status, and a date.
#
# Status lifecycle:
# - +Pendente+: created (e.g. PIX QR generated) but not yet confirmed.
# - +Aprovada+: payment confirmed; the value is credited to the student.
# - +Recusada+: payment rejected; the value is never credited.
#
# Only +Aprovada+ recargas are considered for balance/extract totals.
class Recarga < ApplicationRecord
  # Accepted payment methods.
  FORMAS = [ "PIX", "Cartão de crédito" ].freeze

  # Possible processing statuses.
  STATUS = [ "Aprovada", "Pendente", "Recusada" ].freeze

  # Status that actually credits the student's balance and counts in extracts.
  STATUS_CREDITADO = "Aprovada"

  belongs_to :estudante

  validates :valor, numericality: { greater_than: 0 }
  validates :forma, inclusion: { in: FORMAS }
  validates :status, inclusion: { in: STATUS }
  validates :data, presence: true

  # Scopes used by extracts and dashboards.
  scope :aprovadas, -> { where(status: STATUS_CREDITADO) }
  scope :pendentes, -> { where(status: "Pendente") }
  scope :recusadas, -> { where(status: "Recusada") }

  # @return [Boolean] true when this recarga has already been credited
  def aprovada?
    status == STATUS_CREDITADO
  end

  # Marks this recarga as approved (idempotent).
  #
  # @return [Boolean] true when the record was persisted as approved
  def aprovar!
    return true if aprovada?

    update(status: STATUS_CREDITADO)
  end
end
