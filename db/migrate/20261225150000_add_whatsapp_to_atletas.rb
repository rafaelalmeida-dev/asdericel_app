class AddWhatsappToAtletas < ActiveRecord::Migration[7.2]
  def change
    add_column :atletas, :whatsapp, :string
  end
end
