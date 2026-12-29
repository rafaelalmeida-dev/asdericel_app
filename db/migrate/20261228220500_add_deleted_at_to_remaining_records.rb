class AddDeletedAtToRemainingRecords < ActiveRecord::Migration[7.2]
  def up
    %i[noticias evento_series equipe_comissoes participacoes_eventos].each do |table|
      add_column table, :deleted_at, :datetime, if_not_exists: true
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "As colunas podem conter o histórico de arquivamento."
  end
end
