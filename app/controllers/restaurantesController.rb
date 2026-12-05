# Processa as ações HTTP de consulta e manutenção dos restaurantes.
class RestaurantesController < ApplicationController
  # Lista os restaurantes em ordem alfabética e prepara os totais da tela.
  def index
    @restaurantes = Restaurante.includes(:catracas).order(:nome)
    @total_catracas = Catraca.count
    @total_pisos = @restaurantes.sum(&:total_pisos)
  end

  # Inicializa um restaurante vazio para o formulário de cadastro.
  def new
    @restaurante = Restaurante.new
  end

  # Cria um restaurante com os campos permitidos e redireciona ou reexibe o formulário.
  def create
    @restaurante = Restaurante.new(restaurante_params)
    if @restaurante.save
      redirect_to restaurantes_path, notice: "Restaurante cadastrado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # Carrega o restaurante solicitado para edição.
  def edit
    @restaurante = Restaurante.find(params[:id])
  end

  # Atualiza o restaurante e informa sucesso ou retorna os erros de validação.
  def update
    @restaurante = Restaurante.find(params[:id])
    if @restaurante.update(restaurante_params)
      redirect_to restaurantes_path, notice: "Restaurante atualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # Remove o restaurante quando permitido; caso contrário, exibe os erros associados.
  def destroy
    restaurante = Restaurante.find(params[:id])
    if restaurante.destroy
      redirect_to restaurantes_path, notice: "Restaurante removido."
    else
      redirect_to restaurantes_path, alert: restaurante.errors.full_messages.to_sentence
    end
  end

  private

  def restaurante_params
    params.require(:restaurante)
          .permit(:nome, :campus, :capacidade_por_hora, :total_pisos)
  end
end
