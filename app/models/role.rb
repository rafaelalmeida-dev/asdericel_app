class Role < ApplicationRecord
  include Datafilter
  has_many :users, dependent: :restrict_with_error
  validates :nome, presence: true, uniqueness: true

  def access_type
    case I18n.transliterate(nome.to_s).downcase.strip
    when "administrador", "admin" then :admin
    when "coodtec", "coordenador/tecnico", "coordenador e tecnico" then :coodtec
    when "externo" then :externo
    end
  end

  def self.account_types
    order(:nome).select(&:access_type)
  end

  def type_label
    case access_type
    when :admin then "Administrador"
    when :coodtec then "COODTEC — Coordenador e Técnico"
    when :externo then "Externo"
    else nome
    end
  end

  # Permitir os atributos buscáveis pelo Ransack
  def self.ransackable_attributes(auth_object = nil)
    # array de strings
    %w[
      nome
    ]
  end

  # Permitir as associações buscáveis pelo Ransack
  def self.ransackable_associations(auth_object = nil)
    %w[
    ]
  end
  def to_s
    nome
  end
end
