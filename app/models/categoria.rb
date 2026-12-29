# frozen_string_literal: true

# Associações:

# Atributos:
# string - nome

# Adicione aqui quaisquer métodos ou validações abaixo

class Categoria < ApplicationRecord
  include Datafilter
  self.table_name = "categorias"

  has_and_belongs_to_many :modalidades
  has_many :equipes, dependent: :restrict_with_error
  has_many :vinculos, dependent: :restrict_with_error
  has_many :participacoes_eventos, class_name: "ParticipacaoEvento", dependent: :restrict_with_error
  validates :nome, presence: true

  def self.ransackable_attributes(auth_object = nil)
    %w[nome]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[modalidades]
  end
  def to_s
    nome_exibicao
  end

  def nome_exibicao
    return nome if nome.to_s.match?(/\b(?:fem(?:inino|inina)?|masc(?:ulino|ulina)?|mist[oa])\b/i)

    sufixo = case sexo.to_s.strip.downcase
    when "f", "fem", "feminino", "feminina" then "Feminino"
    when "m", "masc", "masculino", "masculina" then "Masculino"
    when "misto", "mista" then "Misto"
    end
    [nome, sufixo].compact.join(" ")
  end
end
