module FichasCadastrais
  extend ActiveSupport::Concern

  private

  def renderizar_ficha(cadastro)
    response.headers["Cache-Control"] = "no-store"
    vinculos = cadastro.pessoa.vinculos.includes(:modalidade, :categoria, :funcao)
    ficha = FichaCadastral.new(cadastro, vinculos)

    respond_to do |format|
      format.html { render "shared/ficha_cadastral", locals: { ficha: ficha }, layout: false }
      format.pdf do
        send_data ficha.pdf, filename: "ficha-#{ficha.tipo}-#{cadastro.id}.pdf",
          type: "application/pdf", disposition: "attachment"
      end
    end
  end

  def enviar_anexo(cadastro, campo)
    return head :not_found unless AnexosCadastrais::CAMPOS.keys.map(&:to_s).include?(campo)

    anexo = cadastro.public_send(campo)
    return head :not_found unless anexo.attached?

    response.headers["Cache-Control"] = "no-store"
    send_data anexo.download, filename: anexo.filename.to_s, type: anexo.content_type,
      disposition: campo == "foto" ? "inline" : "attachment"
  rescue ActiveStorage::FileNotFoundError
    head :not_found
  end

  def manter_apenas_arquivos_enviados(atributos)
    AnexosCadastrais::CAMPOS.each_key do |campo|
      atributos.delete(campo) unless atributos[campo].is_a?(ActionDispatch::Http::UploadedFile)
    end
    atributos
  end
end
