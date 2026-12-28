# frozen_string_literal: true

# Associações:

# Atributos:
# string - nome

# Adicione aqui quaisquer métodos ou validações abaixo
class Equipe < ApplicationRecord
  include Datafilter

  belongs_to :modalidade
  belongs_to :categoria, optional: true

  has_many :atleta_equipes, dependent: :destroy
  has_many :atletas, through: :atleta_equipes
  has_many :equipe_comissoes, class_name: "EquipeComissao", dependent: :destroy
  has_many :participacoes_eventos, class_name: "ParticipacaoEvento", dependent: :restrict_with_error

  normalizes :prefixo_codigo, with: ->(prefixo) { prefixo.strip.upcase }

  validates :nome, presence: true
  validates :modalidade_id, presence: true
  validates :prefixo_codigo, format: { with: /\A[A-Z]{2,8}\z/ }
  validate :comissao_compativel_com_equipe, on: :update

  ransacker :codigo do |parent|
    CodigoRegistro.expressao(parent.table[:id], parent.table[:prefixo_codigo])
  end

  def codigo
    CodigoRegistro.formatar(prefixo_codigo, id)
  end

  def rotulo
    "#{codigo} · #{nome}"
  end

  def vinculos_de_comissao
    vinculos = Vinculo.where(modalidade_id: modalidade_id, ativo: true)
      .joins(:funcao).where.not("LOWER(TRIM(funcoes.nome)) = ?", "atleta")
    categoria_id ? vinculos.where(categoria_id: categoria_id) : vinculos
  end

  def elenco_atual
    atletas = self.atletas.includes(:pessoa).filter_map do |atleta|
      { "pessoa_id" => atleta.pessoa_id, "nome" => atleta.pessoa.nome, "funcao" => "Atleta" } if atleta.pessoa
    end
    comissao = vinculos_de_comissao.where(id: equipe_comissoes.select(:vinculo_id))
      .includes(:pessoa, :funcao).filter_map do |vinculo|
        if vinculo.pessoa
          { "pessoa_id" => vinculo.pessoa_id, "nome" => vinculo.pessoa.nome, "funcao" => vinculo.funcao.nome }
        end
      end
    (atletas + comissao).uniq.sort_by { |membro| [membro["funcao"], membro["nome"]] }
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[nome codigo]
  end

  # Permitir as associações buscáveis pelo Ransack
  def self.ransackable_associations(auth_object = nil)
    %w[
      modalidade
    ]
  end

  private

  def comissao_compativel_com_equipe
    return unless will_save_change_to_modalidade_id? || will_save_change_to_categoria_id?

    if equipe_comissoes.where.not(vinculo_id: vinculos_de_comissao.select(:id)).exists?
      errors.add(:base, "Remova os membros incompatíveis da comissão técnica antes de alterar a modalidade ou a categoria")
    end
  end
end
