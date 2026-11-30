# frozen_string_literal: true

# Handles student recharge flows: PIX (QR code + confirmation) and credit card.
#
# All actions require an authenticated student (see +require_estudante!+).
class RecargasController < ApplicationController
  before_action :require_estudante!

  # Renders the form to choose a recharge method (PIX or credit card).
  #
  # @return [void]
  def new; end

  # Creates a pending PIX recarga and redirects to its refresh-safe show page.
  #
  # Stores the recarga id and PIX token in session so +confirmar_pix+ can
  # validate the confirmation.
  #
  # @return [void]
  def create_pix
    valor = valor_param
    token = SecureRandom.hex(6)

    recarga = current_estudante.recargas.create!(
      valor: valor,
      forma: "PIX",
      status: "Pendente",
      data: Date.today
    )

    session[:pix_recarga_id] = recarga.id
    session[:pix_token]      = token

    redirect_to recarga_pix_show_path(recarga)
  end

  # Renders the PIX page (GET, refresh-safe) for a pending recarga.
  #
  # @return [void]
  def show_pix
    @recarga = current_estudante.recargas.find_by(id: session[:pix_recarga_id])
    return redirect_to(recarga_path, alert: t(".invalid")) unless @recarga

    @valor = @recarga.valor
    @token = session[:pix_token]
    render :pix
  end

  # Confirms a PIX recharge using the token stored in session.
  #
  # On success, marks the pending recarga as Aprovada and credits the balance.
  # On failure, redirects with an alert.
  #
  # @return [void]
  def confirmar_pix
    recarga = current_estudante.recargas.find_by(id: session.delete(:pix_recarga_id))
    token   = session.delete(:pix_token)

    ok = recarga && token && params[:token] == token && recarga.valor.to_f.positive?

    if ok
      recarga.transaction do
        recarga.update!(status: "Aprovada")
        current_estudante.update!(saldo: (current_estudante.saldo + recarga.valor).round(2))
      end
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
      registrar_recarga(valor, "Cartão de crédito")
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

  # @return [Boolean] minimal validation for card number, CVV and value
  def cartao_valido?(numero, cvv, valor)
    numero.length >= 13 && cvv.length >= 3 && valor.positive?
  end

  # @param valor [Numeric]
  # @param forma [String]
  # @return [Recarga]
  def registrar_recarga(valor, forma)
    current_estudante.adicionar_recarga(
      Recarga.new(valor: valor, forma: forma, data: Date.today)
    )
  end
end
