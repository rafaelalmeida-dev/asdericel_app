# frozen_string_literal: true

# Associações:
# sexo
# estadocivil

# Atributos:
# string - nome
# string - nome_social
# string - nomeconhecido
# string - pai
# string - mae
# date - data_nascimento
# string - cpf
# integer - cinrg
# string - orgaoemissor
# date - dataexpedicao
# string - passaporte
# string - profissao

# Adicione aqui quaisquer métodos ou validações abaixo
class Pessoa < ApplicationRecord
  include Datafilter

  has_one :associado, dependent: :restrict_with_error
  has_many :atletas, dependent: :restrict_with_error
  has_many :dirigentes, dependent: :restrict_with_error
  has_many :vinculos, dependent: :restrict_with_error

  scope :aptas_para_vinculo, -> {
    where(id: Associado.select(:pessoa_id)).or(where(id: Atleta.select(:pessoa_id)))
  }

  belongs_to :sexo
  belongs_to :estado_civil, class_name: 'EstadoCivil'
  # belongs_to :ensino


  # Permitir os atributos buscáveis pelo Ransack
  def self.ransackable_attributes(auth_object = nil)
    # array de strings
    %w[
      nome
      nomesocial
      nomeconhecido
      pai
      mae
      datanascimento
      cpf
      cinrg
      orgaoemissor
      dataexpedicao
      passaporte
      profissao
    ]
  end

  # Permitir as associações buscáveis pelo Ransack
  def self.ransackable_associations(auth_object = nil)
    %w[
      sexo
      estado_civil
    ]
  end
  def to_s
    cpf.present? ? "#{nome} - #{cpf}" : nome
  end
end
