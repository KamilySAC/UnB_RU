# Processa as ações HTTP de cadastro, edição e remoção de catracas.
class CatracasController < ApplicationController
  # Carrega o restaurante e prepara uma catraca vazia para o formulário.
  def new
    @restaurante = Restaurante.find(params[:restaurante_id])
    @catraca = @restaurante.catracas.build
  end

  # Cria uma catraca vinculada ao restaurante informado.
  def create
    @restaurante = Restaurante.find(params[:restaurante_id])
    @catraca = @restaurante.catracas.build(catraca_params)
    if @catraca.save
      redirect_to restaurantes_path, notice: "Catraca cadastrada."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # Carrega a catraca solicitada para edição.
  def edit
    @catraca = Catraca.find(params[:id])
  end

  # Atualiza a catraca e informa sucesso ou retorna os erros de validação.
  def update
    @catraca = Catraca.find(params[:id])
    if @catraca.update(catraca_params)
      redirect_to restaurantes_path, notice: "Catraca atualizada."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # Remove a catraca quando permitido; caso contrário, exibe os erros associados.
  def destroy
    catraca = Catraca.find(params[:id])
    if catraca.destroy
      redirect_to restaurantes_path, notice: "Catraca removida."
    else
      redirect_to restaurantes_path, alert: catraca.errors.full_messages.to_sentence
    end
  end

  private

  def catraca_params
    params.require(:catraca).permit(:nome, :piso, :status)
  end
end
