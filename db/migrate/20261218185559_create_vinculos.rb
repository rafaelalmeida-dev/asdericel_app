# frozen_string_literal: true

class CreateVinculos < ActiveRecord::Migration[7.2]
  def up
    unless table_exists?(:vinculos)
      create_table :vinculos do |t|
        t.references :pessoa, null: false, foreign_key: true
        t.references :modalidade, null: false, foreign_key: true
        t.references :categoria, null: false, foreign_key: true
        t.references :sexo, foreign_key: true
        t.references :funcao, null: false, foreign_key: true
        t.references :federacao, foreign_key: true
        t.string :numero_federado
        t.date :data_inicio
        t.date :data_fim
        t.boolean :ativo, default: true, null: false
        t.string :created_by
        t.string :updated_by
        t.datetime :deleted_at
        t.timestamps
      end

      add_index :vinculos, :ativo
      add_index :vinculos, :deleted_at
    end
  end

  def down
    drop_table :vinculos if table_exists?(:vinculos)
  end
end
