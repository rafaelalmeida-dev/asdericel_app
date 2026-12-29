class EquipeComissao < ApplicationRecord
  include Datafilter

  self.table_name = "equipe_comissoes"

  belongs_to :equipe
  belongs_to :vinculo

  validates :vinculo_id, uniqueness: { scope: :equipe_id }
  validate :vinculo_disponivel, if: -> { will_save_change_to_vinculo_id? || (will_save_change_to_deleted_at? && deleted_at.nil?) }

  private

  def vinculo_disponivel
    return if equipe && vinculo_id && equipe.vinculos_de_comissao.exists?(vinculo_id)

    errors.add(:vinculo, "deve estar ativo na modalidade e na categoria da equipe, com função de comissão técnica")
  end
end
