# frozen_string_literal: true

# Associações:

# Atributos:
# string - nome
# string - edicacao
# string - promotor
# string - local
# datetime - datainicio
# datetime - datafim

# Adicione aqui quaisquer métodos ou validações abaixo
class Evento < ApplicationRecord
  include Datafilter

  belongs_to :evento_serie, inverse_of: :eventos
  belongs_to :modalidade, optional: true
  has_many :atleta_eventos, dependent: :destroy
  has_many :atletas, through: :atleta_eventos
  has_many :participacoes_eventos, class_name: "ParticipacaoEvento", dependent: :restrict_with_error

  before_validation :preparar_evento_serie
  normalizes :edicacao, with: ->(edicacao) { edicacao.strip.presence }
  validates :nome, presence: true
  validates :edicacao, presence: true, if: -> { new_record? && evento_serie_id.present? }
  validates :edicacao, uniqueness: { scope: :evento_serie_id, case_sensitive: false },
    allow_blank: true, if: -> { evento_serie_id.present? }
  validate :validar_periodo

  delegate :codigo, to: :evento_serie, allow_nil: true

  def rotulo
    [codigo, nome, edicacao.presence].compact.join(" · ")
  end

  def modalidades_exibidas
    return modalidade.nome if modalidade

    participacoes_eventos.filter_map { |participacao| participacao.equipe.modalidade&.nome }.uniq.join(", ")
  end

  # Permitir os atributos buscáveis pelo Ransack
  def self.ransackable_attributes(auth_object = nil)
    # array de strings
    %w[
      nome
      edicacao
      promotor
      local
      datainicio
      datafim
    ]
  end

  # Permitir as associações buscáveis pelo Ransack
  def self.ransackable_associations(auth_object = nil)
    %w[evento_serie]
  end

  private

  def preparar_evento_serie
    if evento_serie_id.nil? && !evento_serie && nome.present?
      build_evento_serie(nome: nome)
    end
    self.nome = evento_serie.nome if nome.blank? && evento_serie
  end

  def validar_periodo
    if datainicio && datafim && datafim < datainicio
      errors.add(:datafim, "não pode ser anterior à data inicial")
    end
  end
end
