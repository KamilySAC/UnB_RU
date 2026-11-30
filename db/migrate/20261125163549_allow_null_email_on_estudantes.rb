class AllowNullEmailOnEstudantes < ActiveRecord::Migration[8.1]
  def change
    unless column_exists?(:estudantes, :email)
      add_column :estudantes, :email, :string
    end
    change_column_null :estudantes, :email, true
  end
endclass AllowNullEmailOnEstudantes < ActiveRecord::Migration[8.1]
  def change
    change_column_null :estudantes, :email, true
  end
end
