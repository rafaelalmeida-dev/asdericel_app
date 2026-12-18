# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

%w[Administrador Coordenador/Técnico Externo].each do |nome|
  Role.find_or_create_by!(nome: nome)
end

%w[SOLTEIRO CASADO DIVORCIADO VIÚVO SEPARADO].each do |nome|
  EstadoCivil.find_or_create_by!(nome: nome)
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
