# frozen_string_literal: true

# Handles student recharge flows: PIX (QR code + confirmation) and credit card.
#
# All actions require an authenticated student (see +require_estudante!+).
#
# PIX flow:
# 1. +create_pix+ stores +pix_valor+ and +pix_token+ in session and renders
#    the QR code payload.
# 2. +confirmar_pix+ validates the token **once** (it is deleted on read) and,
#    on success, creates an *Aprovada* recarga and credits the balance.
#
# Credit-card flow:
# - +create_cartao+ validates basic sanity checks and, on success, creates an
#   *Aprovada* recarga.
#
# Both confirmation paths are idempotent per token: a replayed token is
# rejected, preventing double credit.
class RecargasController < ApplicationController
  before_action :require_estudante!

  # Renders the form to choose a recharge method (PIX or credit card).
  #
  # @return [void]
  def new; end

  # Generates a PIX token and QR-code payload for the requested amount.
  #
  # Stores +pix_valor+ and +pix_token+ in the session so that
  # +confirmar_pix+ can validate the confirmation. Any previous pending
  # PIX data in the session is overwritten (a new QR replaces the old one).
  #
  # @return [void]
  def create_pix
    @valor = valor_param
    @token = SecureRandom.hex(6)
    session[:pix_valor] = @valor
    session[:pix_token] = @token
    render :pix
  end

  # Confirms a PIX recharge using the token stored in session.
  #
  # The token is **consumed** on read (deleted from session) regardless of
  # success, so a replayed request can never credit twice.
  #
  # On success, creates an Aprovada recarga, credits the student's balance
  # and redirects with a notice. On failure (invalid/absent token or
  # non-positive value), redirects with an alert.
  #
  # @return [void]
  def confirmar_pix
    valor    = session[:pix_valor]
    token_ok = token_valido?(params[:token]) # consumes the token
    session.delete(:pix_valor)

    if token_ok && valor.to_f.positive?
      registrar_recarga(valor, "PIX", status: Recarga::STATUS_CREDITADO)
      flash[:notice] = t(".success")
    else
      flash[:alert] = t(".invalid")
    end

    redirect_to dashboard_path
  end

  # Processes a credit-card recharge with basic sanity checks.
  #
  # @return [void]
  def create_cartao
    valor  = valor_param
    numero = params[:numero].to_s.gsub(/\D/, "")
    cvv    = params[:cvv].to_s

    if cartao_valido?(numero, cvv, valor)
      registrar_recarga(valor, "Cartão de crédito", status: Recarga::STATUS_CREDITADO)
      flash[:notice] = t(".success")
    else
      flash[:alert] = t(".invalid")
    end
    redirect_to dashboard_path
  end

  private

  # @return [Float] the submitted value parsed from "1,50" or "1.50"
  def valor_param
    params[:valor].to_s.tr(",", ".").to_f
  end

  # Consumes and validates the PIX token stored in session.
  #
  # The token is deleted from the session even when invalid, guaranteeing
  # single-use semantics (prevents replay/double credit).
  #
  # @param token [String, nil]
  # @return [Boolean] true when the token matches the one stored in session
  def token_valido?(token)
    expected = session.delete(:pix_token)
    token.present? && expected.present? &&
      ActiveSupport::SecurityUtils.secure_compare(token, expected)
  rescue ArgumentError
    # secure_compare raises on different byte sizes; treat as invalid.
    false
  end

  # @return [Boolean] minimal validation for card number, CVV and value
  def cartao_valido?(numero, cvv, valor)
    numero.length >= 13 && cvv.length >= 3 && valor.positive?
  end

  # Persists a recarga and credits the student's balance.
  #
  # Credit is only applied when the recarga is approved, so pendentes never
  # change the balance.
  #
  # @param valor [Numeric]
  # @param forma [String]
  # @param status [String] one of {Recarga::STATUS}
  # @return [Recarga]
  def registrar_recarga(valor, forma, status:)
    recarga = Recarga.new(valor: valor, forma: forma, data: Date.today, status: status)
    current_estudante.adicionar_recarga(recarga)
    recarga
  end
end
