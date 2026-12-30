class AddInformacoesSaudeToCadastros < ActiveRecord::Migration[7.2]
  def change
    add_column :associados, :informacoes_saude, :text
    add_column :atletas, :informacoes_saude, :text
  end
end
