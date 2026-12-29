class EventoSerie < ApplicationRecord
  include Datafilter

  self.table_name = "evento_series"

  has_many :eventos, dependent: :restrict_with_error
  validates :nome, presence: true

  ransacker :codigo do |parent|
    CodigoRegistro.expressao(parent.table[:id], Arel::Nodes.build_quoted("E"))
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[codigo nome]
  end

  def codigo
    CodigoRegistro.formatar("E", id)
  end

  def rotulo
    "#{codigo} · #{nome}"
  end
end
