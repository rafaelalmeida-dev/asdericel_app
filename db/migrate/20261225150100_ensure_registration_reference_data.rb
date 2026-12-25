class EnsureRegistrationReferenceData < ActiveRecord::Migration[7.2]
  def up
    ensure_names("roles", [
      ["Administrador", "Admin"],
      ["COODTEC", "Coordenador/Técnico", "Coordenador e Técnico"],
      ["Externo"]
    ])
    ensure_names("estados_civis", %w[Solteiro Casado Divorciado Viúvo Separado].map { |name| [name, "#{name}(a)", "#{name} (a)"] })
    ensure_names("funcoes", ["Atleta", "Técnico", "Auxiliar técnico", "Massagista", "Apoio", "Fisioterapeuta"].map { |name| [name] })
  end

  def down
    # Reference rows may already have been assigned to registrations.
  end

  private

  def ensure_names(table, groups)
    table = connection.quote_table_name(table)
    names = connection.select_values("SELECT nome FROM #{table} WHERE deleted_at IS NULL").map { |name| normalize(name) }
    groups.each do |aliases|
      next if aliases.any? { |name| names.include?(normalize(name)) }

      name = connection.quote(aliases.first)
      execute "INSERT INTO #{table} (nome, created_at, updated_at) VALUES (#{name}, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)"
    end
  end

  def normalize(name)
    I18n.transliterate(name.to_s).strip.downcase
  end
end
