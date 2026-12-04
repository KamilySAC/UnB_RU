class RemoveUnusedCodigoFromRestaurantesAndCatracas < ActiveRecord::Migration[8.1]
  def change
    remove_index :restaurantes, column: :codigo, if_exists: true
    remove_index :catracas, column: %i[restaurante_id codigo], if_exists: true

    remove_column :restaurantes, :codigo, :string, if_exists: true
    remove_column :catracas, :codigo, :string, if_exists: true
  end
end
