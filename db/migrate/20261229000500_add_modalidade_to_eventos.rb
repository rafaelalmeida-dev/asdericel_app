class AddModalidadeToEventos < ActiveRecord::Migration[7.2]
  def change
    add_reference :eventos, :modalidade, foreign_key: { to_table: :modalidades }
  end
end
