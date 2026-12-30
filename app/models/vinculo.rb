# frozen_string_literal: true

# Associações:
# pessoa
# modalidade
# categoria
# sexo
# funcao
# federacao

# Atributos:
# string - numero_federado
# date - data_inicio
# date - data_fim
# boolean - ativo
# datetime - deleted_at
# string - created_by
# string - updated_by

# Adicione aqui quaisquer métodos ou validações abaixo
class Vinculo < ApplicationRecord
  include Datafilter

  belongs_to :pessoa
  belongs_to :modalidade
  belongs_to :categoria
  belongs_to :sexo, optional: true
  belongs_to :funcao
  belongs_to :federacao, optional: true

  attr_accessor :modalidade_ids

  validates :pessoa_id, :modalidade_id, :categoria_id, :funcao_id, presence: true
  validate :data_fim_nao_anterior_a_data_inicio
  validate :pessoa_cadastrada, if: :will_save_change_to_pessoa_id?

  def pessoa_cadastrada
    return if pessoa_id.blank? || Pessoa.aptas_para_vinculo.exists?(pessoa_id)

    errors.add(:pessoa, "deve estar cadastrada como associado ou atleta")
  end

  def data_fim_nao_anterior_a_data_inicio
    return if data_inicio.blank? || data_fim.blank? || data_fim >= data_inicio

    errors.add(:data_fim, "não pode ser anterior à data de início")
  end

  # Permitir os atributos buscáveis pelo Ransack
  def self.ransackable_attributes(auth_object = nil)
    # array de strings
    %w[
      modalidade_id
      categoria_id
      funcao_id
      numero_federado
      data_inicio
      data_fim
      ativo
      deleted_at
      created_by
      updated_by
    ]
  end

  # Permitir as associações buscáveis pelo Ransack
  def self.ransackable_associations(auth_object = nil)
    %w[
      pessoa
      modalidade
      categoria
      sexo
      funcao
      federacao
    ]
  end
end
