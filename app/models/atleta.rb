# frozen_string_literal: true

# Associações:
# pessoa
# camisa
# calca

# Atributos:
# string - numeroSus
# string - peso
# string - altura

# Adicione aqui quaisquer métodos ou validações abaixo
class Atleta < ApplicationRecord
  include Datafilter
  include AnexosCadastrais

  belongs_to :pessoa
  belongs_to :ensino, optional: true
  belongs_to :camisa, optional: true
  belongs_to :calca, optional: true
  belongs_to :escola, optional: true

  has_many :atleta_federacoes, dependent: :destroy
  has_many :federacoes, through: :atleta_federacoes

  has_many :atleta_equipes, dependent: :destroy
  has_many :equipes, through: :atleta_equipes

  has_many :atleta_eventos, dependent: :destroy
  has_many :eventos, through: :atleta_eventos
  accepts_nested_attributes_for :pessoa
  accepts_nested_attributes_for :atleta_federacoes, allow_destroy: true
  validates :whatsapp, length: { maximum: 30 }, allow_blank: true
  validates :celular, length: { maximum: 30 }, allow_blank: true

  ransacker :codigo do |parent|
    CodigoRegistro.expressao(parent.table[:id], Arel::Nodes.build_quoted("A"))
  end

  def codigo
    CodigoRegistro.formatar("A", id)
  end

  # Permitir os atributos buscáveis pelo Ransack
  def self.ransackable_attributes(auth_object = nil)
    # array de strings
    %w[
      codigo
      id
      celular
      numeroSus
      peso
      altura
    ]
  end

  # Permitir as associações buscáveis pelo Ransack
  def self.ransackable_associations(auth_object = nil)
    %w[
      pessoa
      camisa
      calca
    ]
  end

  def to_s
    pessoa&.nome.to_s
  end
end
