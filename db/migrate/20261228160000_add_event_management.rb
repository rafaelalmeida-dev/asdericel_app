class AddEventManagement < ActiveRecord::Migration[7.2]
  def up
    create_table :evento_series do |t|
      t.string :nome, null: false
      t.timestamps
    end
    add_reference :eventos, :evento_serie, foreign_key: { to_table: :evento_series }

    execute <<~SQL
      INSERT INTO evento_series (id, nome, created_at, updated_at)
      SELECT id, COALESCE(NULLIF(BTRIM(nome), ''), 'Evento ' || id), created_at, updated_at
      FROM eventos
    SQL
    execute "SELECT setval(pg_get_serial_sequence('evento_series', 'id'), COALESCE(MAX(id), 1), MAX(id) IS NOT NULL) FROM evento_series"
    execute "UPDATE eventos SET evento_serie_id = id"
    change_column_null :eventos, :evento_serie_id, false
    add_index :eventos, "evento_serie_id, LOWER(edicacao)", unique: true,
      where: "edicacao IS NOT NULL AND edicacao <> ''", name: "index_eventos_serie_edicao"

    add_reference :equipes, :categoria, index: false unless column_exists?(:equipes, :categoria_id)
    add_index :equipes, :categoria_id unless index_exists?(:equipes, :categoria_id)
    unless foreign_key_exists?(:equipes, :categorias, column: :categoria_id)
      add_foreign_key :equipes, :categorias, column: :categoria_id
    end
    add_column :equipes, :prefixo_codigo, :string, default: "EQ", null: false
    add_column :escolas, :emec, :string
    add_column :atletas, :celular, :string
    change_column_null :categorias, :sexo, true

    create_table :equipe_comissoes do |t|
      t.references :equipe, null: false, foreign_key: true
      t.references :vinculo, null: false, foreign_key: true
      t.timestamps
      t.index %i[equipe_id vinculo_id], unique: true
    end

    create_table :participacoes_eventos do |t|
      t.references :evento, null: false, foreign_key: true
      t.references :equipe, null: false, foreign_key: true
      t.references :categoria, foreign_key: true
      t.string :classificacao
      t.text :observacoes
      t.jsonb :elenco, default: [], null: false
      t.timestamps
      t.index %i[evento_id equipe_id], unique: true
    end
  end

  def down
    drop_table :participacoes_eventos
    drop_table :equipe_comissoes
    change_column_null :categorias, :sexo, false, ""
    remove_column :atletas, :celular
    remove_column :escolas, :emec
    remove_column :equipes, :prefixo_codigo
    # O vínculo com a categoria pode vir de uma versão anterior. O rollback preserva esses dados.
    remove_index :eventos, name: "index_eventos_serie_edicao"
    remove_reference :eventos, :evento_serie, foreign_key: { to_table: :evento_series }
    drop_table :evento_series
  end
end
