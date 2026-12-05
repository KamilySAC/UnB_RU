# spec/requests/historicos_spec.rb
require "rails_helper"

RSpec.describe "Historicos", type: :request do
  let!(:estudante) do
    Estudante.create!(
      nome: "Arthur Santos",
      matricula: "242009990",
      grupo: "Grupo II",
      saldo: 30.00,
      password: "senha123"           # necessário para o login funcionar
    )
  end

  # Faz o login real, como o navegador faria.
  def logar_estudante
    post login_path, params: { matricula: estudante.matricula, senha: "senha123" }
    expect(response).to redirect_to(dashboard_path) # sanity check
  end

  describe "GET /historico/exportar_pdf" do
    context "quando o estudante possui movimentações no mês atual" do
      before do
        estudante.recargas.create!(
          valor: 50.00,
          forma: "PIX",
          status: "Aprovada",
          data: Date.current
        )
        logar_estudante
      end

      it "retorna status 200 com o arquivo PDF para download" do
        get exportar_historico_pdf_path

        expect(response).to have_http_status(:ok)
        expect(response.content_type).to eq("application/pdf")
        expect(response.headers["Content-Disposition"]).to include('attachment; filename="historico_estudante.pdf"')
        expect(response.body.start_with?("%PDF")).to be true
      end
    end

    context "quando o estudante não possui movimentações no mês atual" do
      before do
        estudante.recargas.destroy_all
        estudante.refeicoes.destroy_all
        logar_estudante
      end

      it "retorna status 422 informando a ausência de movimentações" do
        get exportar_historico_pdf_path

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Não há movimentações registradas no mês atual")
      end
    end

    # caminho triste: tenta exportar o PDF sem nenhum estudante autenticado
    context "quando não há estudante autenticado" do
      before { Estudante.destroy_all }

      it "redireciona para a página inicial com alerta de autenticação" do
        get exportar_historico_pdf_path

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Você precisa estar autenticado como estudante")
      end
    end
  end
end
