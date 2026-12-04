# frozen_string_literal: true

require "rails_helper"

RSpec.describe ExtratosController, type: :controller do
  let(:estudante) { create(:estudante) }

  before { sign_in estudante } # troque pelo helper real do projeto

  describe "GET #recargas" do
    it "lista apenas recargas aprovadas do estudante" do
      aprovada = create(:recarga, estudante: estudante, valor: 50, status: "Aprovada")
      create(:recarga, :pendente, estudante: estudante, valor: 999)
      create(:recarga, :recusada, estudante: estudante, valor: 888)
      create(:recarga, valor: 777) # de outro estudante

      get :recargas

      expect(response).to have_http_status(:ok)
      expect(assigns(:recargas)).to contain_exactly(aprovada)
      expect(assigns(:total)).to eq(50.0)
    end

    it "não soma recargas pendentes no total" do
      create(:recarga, estudante: estudante, valor: 10, status: "Pendente")
      create(:recarga, estudante: estudante, valor: 50, status: "Aprovada")

      get :recargas

      expect(assigns(:total)).to eq(50.0)
    end

    it "total é 0 quando não há recargas" do
      get :recargas
      expect(assigns(:total)).to eq(0)
    end

    it "filtra por intervalo de datas válido" do
      dentro = create(:recarga, estudante: estudante, data: Date.new(2024, 6, 1))
      create(:recarga, estudante: estudante, data: Date.new(2023, 1, 1))

      get :recargas, params: { inicio: "01/01/2024", fim: "31/12/2024" }

      expect(assigns(:recargas)).to contain_exactly(dentro)
    end

    it "ignora datas inválidas (parse_date rescue)" do
      create(:recarga, estudante: estudante, valor: 20)

      get :recargas, params: { inicio: "99/99/9999", fim: "abc" }

      expect(response).to have_http_status(:ok)
      expect(assigns(:total)).to eq(20.0)
    end
  end

  describe "GET #refeicoes" do
    it "lista refeições do estudante e calcula o total" do
      create(:refeicao, estudante: estudante, valor: 10)
      create(:refeicao, estudante: estudante, valor: 5.5)

      get :refeicoes

      expect(assigns(:total)).to eq(15.5)
    end

    it "total é 0 quando não há refeições" do
      get :refeicoes
      expect(assigns(:total)).to eq(0)
    end
  end

  describe "GET #detalhe_recarga" do
    it "mostra recarga aprovada do próprio estudante" do
      recarga = create(:recarga, estudante: estudante, status: "Aprovada")
      get :detalhe_recarga, params: { id: recarga.id }
      expect(response).to have_http_status(:ok)
      expect(assigns(:recarga)).to eq(recarga)
    end

    it "não encontra recarga de outro estudante (IDOR)" do
      alheia = create(:recarga) # outro estudante
      expect {
        get :detalhe_recarga, params: { id: alheia.id }
      }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it "não encontra recarga pendente" do
      pendente = create(:recarga, :pendente, estudante: estudante)
      expect {
        get :detalhe_recarga, params: { id: pendente.id }
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "GET #painel" do
    it "aba default é recargas" do
      get :painel
      expect(assigns(:aba)).to eq("recargas")
    end

    it "aceita aba refeicoes" do
      get :painel, params: { aba: "refeicoes" }
      expect(assigns(:aba)).to eq("refeicoes")
    end

    it "aba inválida cai em recargas" do
      get :painel, params: { aba: "hack" }
      expect(assigns(:aba)).to eq("recargas")
    end

    it "totais não somam recargas pendentes" do
      create(:recarga, estudante: estudante, valor: 100, status: "Aprovada")
      create(:recarga, :pendente, estudante: estudante, valor: 900)
      create(:refeicao, estudante: estudante, valor: 12)

      get :painel

      expect(assigns(:total_recargas)).to eq(100.0)
      expect(assigns(:total_refeicoes)).to eq(12.0)
    end
  end
end
