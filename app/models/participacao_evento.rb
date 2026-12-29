class ParticipacaoEvento < ApplicationRecord
  include Datafilter

  self.table_name = "participacoes_eventos"

  belongs_to :evento
  belongs_to :equipe
  belongs_to :categoria, optional: true
  has_many_attached :anexos

  attr_accessor :atualizar_elenco

  validates :equipe_id, uniqueness: { scope: :evento_id }
  validates :classificacao, length: { maximum: 255 }
  validate :validar_anexos
  before_validation :usar_categoria_da_equipe
  before_save :registrar_elenco, if: :registrar_elenco?

  private

  def usar_categoria_da_equipe
    self.categoria_id ||= equipe&.categoria_id
  end

  def registrar_elenco?
    new_record? || will_save_change_to_equipe_id? || ActiveModel::Type::Boolean.new.cast(atualizar_elenco)
  end

  def registrar_elenco
    self.elenco = equipe.elenco_atual
  end

  def validar_anexos
    return unless attachment_changes.key?("anexos")

    permitidos = %w[image/jpeg image/png image/webp image/gif video/mp4 video/webm video/quicktime]
    if anexos.blobs.any? { |blob| !permitidos.include?(blob.content_type) || blob.byte_size > 50.megabytes }
      errors.add(:anexos, "devem ser fotos ou vídeos de até 50 MB por arquivo")
    end
  end
end
