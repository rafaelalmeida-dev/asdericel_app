# frozen_string_literal: true

# Associações:
# pessoa

# Atributos:
# string - celular
# string - email
# string - instagram
# string - observacao

# Adicione aqui quaisquer métodos ou validações abaixo
class Associado < ApplicationRecord
  include Datafilter

  TIPOS_SOCIO = [
    "Sócio fundador",
    "Sócio efetivo",
    "Sócio contribuinte",
    "Sócio honorário"
  ].freeze

  belongs_to :pessoa
  accepts_nested_attributes_for :pessoa

  validates :tipo_socio, inclusion: { in: TIPOS_SOCIO }, allow_blank: true
  validates :whatsapp, length: { maximum: 30 }, allow_blank: true
  validate :cpf_obrigatorio, if: -> { new_record? || will_save_change_to_pessoa_id? || pessoa&.will_save_change_to_cpf? }
  validate :nome_obrigatorio, if: -> { new_record? || will_save_change_to_pessoa_id? || pessoa&.will_save_change_to_nome? }

  def inativar
    update_columns(ativo: false, updated_at: Time.current)
  end

  before_validation :preencher_data_cadastro

  def preencher_data_cadastro
    self.data_cadastro ||= created_at&.to_date || Date.current
  end

  # Permitir os atributos buscáveis pelo Ransack
  def self.ransackable_attributes(auth_object = nil)
    # array de strings
    %w[
      celular
      email
      instagram
      observacao
      tipo_socio
      whatsapp
      data_cadastro
      ativo
    ]
  end

  # Permitir as associações buscáveis pelo Ransack
  def self.ransackable_associations(auth_object = nil)
    %w[
      pessoa
    ]
  end

  private

  def cpf_obrigatorio
    errors.add(:"pessoa.cpf", :blank) if pessoa&.cpf.blank?
  end

  def nome_obrigatorio
    errors.add(:"pessoa.nome", :blank) if pessoa&.nome.blank?
  end
end
