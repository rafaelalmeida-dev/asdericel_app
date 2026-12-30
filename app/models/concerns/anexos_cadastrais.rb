module AnexosCadastrais
  extend ActiveSupport::Concern

  FOTO = { label: "Foto 3x4", types: %w[image/jpeg image/png], size_mb: 5, format: "JPG ou PNG" }.freeze
  PDF = { types: %w[application/pdf], size_mb: 15, format: "PDF" }.freeze
  CAMPOS = {
    foto: FOTO,
    atestado_medico: PDF.merge(label: "Atestado médico"),
    documento_identificacao: PDF.merge(label: "CPF ou documento com foto"),
    ficha_assinada: PDF.merge(label: "Ficha assinada")
  }.freeze

  included do
    CAMPOS.each_key { |campo| has_one_attached campo }
    validates :informacoes_saude, length: { maximum: 500 }
    validate :validar_anexos_cadastrais
  end

  private

  def validar_anexos_cadastrais
    CAMPOS.each do |campo, regras|
      next unless attachment_changes.key?(campo.to_s)

      anexo = public_send(campo)
      next unless anexo.attached?

      blob = anexo.blob
      next if regras[:types].include?(blob.content_type) && blob.byte_size.in?(1..regras[:size_mb].megabytes)

      errors.add(campo, "deve ser um arquivo #{regras[:format]} de até #{regras[:size_mb]} MB")
    end
  end
end
