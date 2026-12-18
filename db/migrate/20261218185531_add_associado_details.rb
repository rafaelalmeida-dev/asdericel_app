# frozen_string_literal: true

class AddAssociadoDetails < ActiveRecord::Migration[7.2]
  def up
    add_column :associados, :tipo_socio, :string unless column_exists?(:associados, :tipo_socio)
    add_column :associados, :whatsapp, :string unless column_exists?(:associados, :whatsapp)
    add_column :associados, :data_cadastro, :date unless column_exists?(:associados, :data_cadastro)
    add_column :associados, :ativo, :boolean, default: true, null: false unless column_exists?(:associados, :ativo)

    execute <<~SQL
      UPDATE associados
      SET data_cadastro = DATE(created_at),
          ativo = TRUE
      WHERE data_cadastro IS NULL OR ativo IS NULL
    SQL

    add_index :associados, :tipo_socio unless index_exists?(:associados, :tipo_socio)
    add_index :associados, :data_cadastro unless index_exists?(:associados, :data_cadastro)
  end

  def down
    remove_index :associados, :tipo_socio if index_exists?(:associados, :tipo_socio)
    remove_index :associados, :data_cadastro if index_exists?(:associados, :data_cadastro)
    remove_column :associados, :tipo_socio if column_exists?(:associados, :tipo_socio)
    remove_column :associados, :whatsapp if column_exists?(:associados, :whatsapp)
    remove_column :associados, :data_cadastro if column_exists?(:associados, :data_cadastro)
    remove_column :associados, :ativo if column_exists?(:associados, :ativo)
  end
end
