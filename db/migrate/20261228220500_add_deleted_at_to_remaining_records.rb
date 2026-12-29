class AddDeletedAtToRemainingRecords < ActiveRecord::Migration[7.2]
  def change
    %i[noticias evento_series equipe_comissoes participacoes_eventos].each do |table|
      add_column table, :deleted_at, :datetime
    end
  end
end
