# frozen_string_literal: true

require "rails_helper"

RSpec.describe RecargasController, type: :controller do
  let(:estudante) { create(:estudante) }

  before { logar_como(estudante) }

  describe "GET #new" do
    it "renderiza o formulário" do
      get :new
      expect(response).to have_http_status(:ok)
      expect(response).to render_template(:new)
    end
  end

  describe "POST #create_pix" do
    it "guarda valor e token na sessão e renderiza o QR" do
      post :create_pix, params: { valor: "1,50" }

      expect(response).to have_http_status(:ok)
      expect(response).to render_template(:pix)
      expect(session[:pix_valor]).to eq(1.5)
      expect(session[:pix_token]).to be_present
      expect(assigns(:valor)).to eq(1.5)
    end
  end

  describe "POST #confirmar_pix" do
    before do
      post :create_pix, params: { valor: "10,00" }
      @token = session[:pix_token]
    end

    it "credita o saldo e cria recarga aprovada com token válido" do
      expect {
        post :confirmar_pix, params: { token: @token }
      }.to change(Recarga, :count).by(1)

      recarga = Recarga.last
      expect(recarga.status).to eq("Aprovada")
      expect(recarga.forma).to eq("PIX")
      expect(recarga.valor).to eq(10.0)
      expect(flash[:notice]).to be_present
      expect(response).to redirect_to(dashboard_path)
    end

    it "rejeita token reutilizado (single-use) e não credita em dobro" do
      post :confirmar_pix, params: { token: @token } # primeira confirmação
      expect {
        post :confirmar_pix, params: { token: @token } # replay
      }.not_to change(Recarga, :count)
      expect(flash[:alert]).to be_present
    end

    it "rejeita token inválido" do
      expect {
        post :confirmar_pix, params: { token: "deadbeef" }
      }.not_to change(Recarga, :count)
      expect(flash[:alert]).to be_present
    end

    it "rejeita valor zero mesmo com token válido" do
      session[:pix_valor] = 0.0
      expect {
        post :confirmar_pix, params: { token: @token }
      }.not_to change(Recarga, :count)
      expect(flash[:alert]).to be_present
    end
  end

  describe "POST #create_cartao" do
    let(:params_ok) do
      { valor: "20,00", numero: "4111 1111 1111 1111", cvv: "123" }
    end

    it "cria recarga aprovada com dados válidos" do
      expect {
        post :create_cartao, params: params_ok
      }.to change(Recarga, :count).by(1)
      expect(Recarga.last.status).to eq("Aprovada")
      expect(flash[:notice]).to be_present
    end

    it "rejeita cartão inválido" do
      expect {
        post :create_cartao, params: params_ok.merge(numero: "123", cvv: "1")
      }.not_to change(Recarga, :count)
      expect(flash[:alert]).to be_present
    end

    it "rejeita valor não positivo" do
      expect {
        post :create_cartao, params: params_ok.merge(valor: "0")
      }.not_to change(Recarga, :count)
      expect(flash[:alert]).to be_present
    end
  end
end
