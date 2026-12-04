require "rails_helper"

RSpec.describe "Gestão de restaurantes e catracas", type: :request do
  let(:restaurante) do
    Restaurante.create!(
      nome: "Restaurante de teste",
      capacidade_por_hora: 100,
      total_pisos: 2
    )
  end

  describe "restaurantes" do
    it "exibe os formulários de novo e edição" do
      get new_restaurante_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Novo restaurante")

      get edit_restaurante_path(restaurante)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Editar restaurante")
    end

    it "lista restaurantes e catracas associadas" do
      restaurante.catracas.create!(nome: "Catraca 01", piso: 1, status: :online)

      get restaurantes_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Restaurante de teste", "Catraca 01", "Adicionar catraca")
    end

    it "cria um restaurante válido" do
      parametros = {
        nome: "RU Novo",
        campus: "Darcy Ribeiro",
        capacidade_por_hora: 100,
        total_pisos: 2
      }

      expect do
        post restaurantes_path, params: { restaurante: parametros }
      end.to change(Restaurante, :count).by(1)

      expect(response).to redirect_to(restaurantes_path)
    end

    it "rejeita restaurante sem nome" do
      expect do
        post restaurantes_path, params: {
          restaurante: { capacidade_por_hora: 100, total_pisos: 2 }
        }
      end.not_to change(Restaurante, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Nome")
    end

    it "rejeita nome duplicado e atualiza o restaurante" do
      restaurante

      expect do
        post restaurantes_path, params: {
          restaurante: { nome: restaurante.nome, capacidade_por_hora: 100, total_pisos: 2 }
        }
      end.not_to change(Restaurante, :count)
      expect(response).to have_http_status(:unprocessable_content)

      patch restaurante_path(restaurante), params: { restaurante: { nome: "RU Atualizado" } }
      expect(response).to redirect_to(restaurantes_path)
      expect(restaurante.reload.nome).to eq("RU Atualizado")
    end

    it "reexibe o formulário quando a atualização não é válida" do
      outro_restaurante = Restaurante.create!(
        nome: "Outro restaurante",
        capacidade_por_hora: 100,
        total_pisos: 1
      )

      patch restaurante_path(restaurante), params: { restaurante: { nome: outro_restaurante.nome } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Editar restaurante")
      expect(restaurante.reload.nome).to eq("Restaurante de teste")
    end

    it "remove um restaurante sem catracas" do
      restaurante

      expect do
        delete restaurante_path(restaurante)
      end.to change(Restaurante, :count).by(-1)

      expect(response).to redirect_to(restaurantes_path)
      expect(flash[:notice]).to eq("Restaurante removido.")
    end

    it "não remove um restaurante que possui catracas" do
      restaurante.catracas.create!(nome: "Catraca 01", piso: 1, status: :online)

      expect do
        delete restaurante_path(restaurante)
      end.not_to change(Restaurante, :count)

      expect(response).to redirect_to(restaurantes_path)
      expect(flash[:alert]).to be_present
    end
  end

  describe "catracas" do
    let(:parametros_validos) do
      { nome: "Catraca Nova", piso: 1, status: "online" }
    end

    it "cria catraca associada ao restaurante" do
      expect do
        post restaurante_catracas_path(restaurante), params: { catraca: parametros_validos }
      end.to change(Catraca, :count).by(1)

      expect(response).to redirect_to(restaurantes_path)
      expect(restaurante.catracas.last.nome).to eq("Catraca Nova")
    end

    it "rejeita nome de catraca duplicado no mesmo restaurante" do
      restaurante.catracas.create!(nome: "Catraca Nova", piso: 1, status: :online)

      expect do
        post restaurante_catracas_path(restaurante), params: { catraca: parametros_validos }
      end.not_to change(Catraca, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "permite o mesmo nome de catraca em outro restaurante" do
      outro_restaurante = Restaurante.create!(
        nome: "Outro restaurante",
        capacidade_por_hora: 100,
        total_pisos: 1
      )
      restaurante.catracas.create!(nome: "Catraca 01", piso: 1, status: :online)

      expect do
        post restaurante_catracas_path(outro_restaurante),
             params: { catraca: parametros_validos.merge(nome: "Catraca 01") }
      end.to change(Catraca, :count).by(1)

      expect(response).to redirect_to(restaurantes_path)
    end

    it "rejeita catraca em piso acima do total do restaurante" do
      expect do
        post restaurante_catracas_path(restaurante), params: {
          catraca: parametros_validos.merge(piso: 3)
        }
      end.not_to change(Catraca, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "exibe os formulários de nova e edição" do
      get new_restaurante_catraca_path(restaurante)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Nova catraca para Restaurante de teste")

      catraca = restaurante.catracas.create!(parametros_validos)
      get edit_catraca_path(catraca)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Editar catraca")
    end

    it "atualiza o estado da catraca" do
      catraca = restaurante.catracas.create!(parametros_validos)

      patch catraca_path(catraca), params: { catraca: { status: "offline" } }

      expect(response).to redirect_to(restaurantes_path)
      expect(catraca.reload.status).to eq("offline")
    end

    it "reexibe o formulário quando a atualização da catraca não é válida" do
      catraca = restaurante.catracas.create!(parametros_validos)

      patch catraca_path(catraca), params: { catraca: { piso: 3 } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Editar catraca")
      expect(catraca.reload.piso).to eq(1)
    end

    it "remove uma catraca sem acessos" do
      catraca = restaurante.catracas.create!(parametros_validos)

      expect do
        delete catraca_path(catraca)
      end.to change(Catraca, :count).by(-1)

      expect(response).to redirect_to(restaurantes_path)
      expect(flash[:notice]).to eq("Catraca removida.")
    end

    it "não remove uma catraca que possui acessos" do
      catraca = restaurante.catracas.create!(parametros_validos)
      catraca.acessos.create!(
        matricula_discente: "MAT-TESTE",
        turno: "Almoço",
        modo_validacao: "Cartão",
        tarifa: 2.50,
        status_acesso: :liberado,
        status_catraca: :online,
        ocorrido_em: Time.current
      )

      expect do
        delete catraca_path(catraca)
      end.not_to change(Catraca, :count)

      expect(response).to redirect_to(restaurantes_path)
      expect(flash[:alert]).to be_present
    end

    it "retorna not found ao abrir cadastro para restaurante inexistente" do
      expect do
        get new_restaurante_catraca_path(restaurante_id: -1)
      end.not_to change(Catraca, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end
