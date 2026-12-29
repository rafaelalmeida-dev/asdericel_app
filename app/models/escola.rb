# frozen_string_literal: true

# Associações:

# Atributos:
# string - nome
# string - inep
# string - telefone
# string - municipio
# string - estado

# Adicione aqui quaisquer métodos ou validações abaixo
class Escola < ApplicationRecord
  include Datafilter
  has_many :atletas, dependent: :restrict_with_error


  # Permitir os atributos buscáveis pelo Ransack
  def self.ransackable_attributes(auth_object = nil)
    # array de strings
    %w[
      nome
      inep
      emec
      telefone
      municipio
      estado
    ]
  end

  # Permitir as associações buscáveis pelo Ransack
  def self.ransackable_associations(auth_object = nil)
    %w[
    ]
  end
end
