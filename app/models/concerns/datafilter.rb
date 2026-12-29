module Datafilter
  extend ActiveSupport::Concern

  included do
    default_scope { where(deleted_at: nil) }
    scope :with_deleted, -> { unscope(where: :deleted_at) }
  end

  def destroy
    return self unless persisted?

    self.class.transaction(requires_new: true) do
      registro = self.class.with_deleted.lock.find(id)
      if registro.deleted_at
        self.deleted_at = registro.deleted_at
        return self
      end

      return false if arquivo_bloqueado?

      # Active Storage mantém os anexos vinculados ao registro arquivado.
      reflexoes_de_arquivo.each do |reflexao|
        next unless reflexao.options[:dependent] == :destroy && reflexao.klass < Datafilter

        association(reflexao.name).scope.find_each(&:destroy!)
      end

      agora = Time.current
      raise ActiveRecord::Rollback unless update_columns(deleted_at: agora, updated_at: agora)

      self
    end || false
  end

  def delete
    destroy
  end

  private

  def reflexoes_de_arquivo
    self.class.reflect_on_all_associations.select { |reflexao| reflexao.options[:dependent] }
  end

  def arquivo_bloqueado?
    bloqueado = reflexoes_de_arquivo.any? do |reflexao|
      reflexao.options[:dependent] == :restrict_with_error && association(reflexao.name).scope.exists?
    end
    errors.add(:base, "Há registros vinculados.") if bloqueado
    bloqueado
  end
end
