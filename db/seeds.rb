# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

{ admin: "Administrador", coodtec: "COODTEC", externo: "Externo" }.each do |type, name|
  Role.find_or_create_by!(nome: name) unless Role.account_types.any? { |role| role.access_type == type }
end

%w[Solteiro Casado Divorciado Viúvo Separado].each do |name|
  key = I18n.transliterate(name).downcase
  existing = EstadoCivil.pluck(:nome).any? { |item| I18n.transliterate(item.to_s).downcase.sub(/\s*\(a\)\z/, "") == key }
  EstadoCivil.create!(nome: name) unless existing
end

[
  "Atleta",
  "Técnico",
  "Auxiliar técnico",
  "Massagista",
  "Apoio",
  "Fisioterapeuta"
].each do |nome|
  Funcao.find_or_create_by!(nome: nome)
end
