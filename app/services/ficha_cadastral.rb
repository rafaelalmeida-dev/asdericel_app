require "stringio"

class FichaCadastral
  DATA_STATEMENT = "Declaro que as informações registradas são verdadeiras e estou ciente do tratamento dos dados para cadastro esportivo, inscrição em competições e federações, seguro, atendimento de emergência e prestação de contas.".freeze
  SIGNATURES = ["Dirigente ou atleta maior de idade", "Responsável legal (menor de idade)",
    "Técnico / Coordenador de modalidade"].freeze

  attr_reader :cadastro, :pessoa, :vinculos

  def initialize(cadastro, vinculos)
    @cadastro = cadastro
    @pessoa = cadastro.pessoa
    @vinculos = vinculos
  end

  def tipo
    atleta? ? "atleta" : "associado"
  end

  def titulo
    atleta? ? "Ficha cadastral do atleta" : "Ficha cadastral do associado / dirigente esportivo"
  end

  def autorizacao_imagem
    titular = atleta? ? "atleta" : "associado ou dirigente esportivo"
    "Autorizo a captação e a veiculação da imagem do #{titular} em fotos e vídeos institucionais para divulgação das atividades esportivas e relatórios da entidade."
  end

  def sections
    [
      ["Identificação e dados pessoais", [
        ["Nome completo", @pessoa.nome], ["Nome social", @pessoa.nomesocial],
        ["Apelido/Nome Esportivo", @pessoa.nomeconhecido],
        ["Data de nascimento", date(@pessoa.datanascimento)], ["Sexo", @pessoa.sexo],
        ["Estado civil", @pessoa.estado_civil], ["Naturalidade / UF", nil], ["Nacionalidade", nil],
        ["Filiação 1", @pessoa.mae], ["Filiação 2", @pessoa.pai]
      ]],
      ["Documentos", [
        ["CPF", @pessoa.cpf], ["RG", @pessoa.cinrg],
        ["Órgão expedidor / UF", @pessoa.orgaoemissor], ["Data de expedição", date(@pessoa.dataexpedicao)],
        ["Certidão de nascimento (termo / folha / livro)", nil],
        *dados_do_atleta
      ]],
      ["Endereço, contatos e saúde", [
        ["CEP", nil], ["Logradouro", nil], ["Número / complemento", nil], ["Bairro", nil],
        ["Cidade / UF", nil], ["Telefone / WhatsApp", contato], ["E-mail", associado&.email],
        ["Contato de emergência (nome e telefone)", nil]
      ]],
      ["Informações de saúde (opcional)", [
        ["Alergias, medicação contínua ou outras informações relevantes", cadastro.informacoes_saude]
      ]],
      ["Responsável legal (obrigatório para menores de 18 anos)", [
        ["Nome completo", nil], ["Grau de parentesco", nil], ["CPF do responsável", nil]
      ]]
    ]
  end

  def pdf
    foto = foto_para_pdf
    Prawn::Document.new(page_size: "A4", margin: 32) do |pdf|
      top = pdf.cursor
      pdf.image Rails.root.join("app/assets/images/Logo2024.png").to_s, width: 37, at: [0, top]
      pdf.bounding_box([pdf.bounds.right - 52, top], width: 52, height: 68) do
        pdf.stroke_bounds
        if foto
          pdf.image foto, fit: [48, 64], position: :center, vposition: :center
        else
          pdf.move_down 27
          pdf.text "Foto 3x4", size: 8, align: :center
        end
      end
      pdf.move_cursor_to(top)
      pdf.indent(49, 63) do
        pdf.text titulo, size: 19, style: :bold, color: "194777"
        pdf.text "ASDERICEL · Emissão: #{date(Date.current)}", size: 10
      end
      pdf.move_cursor_to(top - 76)
      sections.each do |heading, fields|
        pdf.text heading, size: 10, style: :bold, color: "194777"
        pdf.move_down 3
        rows = fields.each_slice(2).map do |pair|
          cells = pair.map { |label, value| PdfText.normalize("#{label}\n#{value}") }
          cells.one? ? [{ content: cells.first, colspan: 2 }] : cells
        end
        pdf.table rows, width: pdf.bounds.width, column_widths: [pdf.bounds.width / 2] * 2,
          cell_style: { size: 8, padding: 4, border_color: "A6B4C2" }
        pdf.move_down 7
      end
      pdf.text "Termo de ciência e autorizações", size: 10, style: :bold, color: "194777"
      pdf.move_down 4
      pdf.text "[  ] #{DATA_STATEMENT}", size: 8
      pdf.move_down 4
      pdf.text "[  ] #{autorizacao_imagem}", size: 8
      pdf.move_down 19
      pdf.table([SIGNATURES], width: pdf.bounds.width,
        cell_style: { borders: [:top], align: :center, size: 8 })
      if vinculos.any?
        pdf.move_down 12
        pdf.text "Vínculos esportivos", size: 10, style: :bold, color: "194777"
        rows = vinculos.map do |vinculo|
          [vinculo.modalidade, vinculo.categoria, vinculo.funcao, vinculo.ativo? ? "Ativo" : "Inativo"]
            .map { |value| PdfText.normalize(value) }
        end
        pdf.table([["Modalidade", "Categoria", "Função", "Situação"], *rows], header: true,
          width: pdf.bounds.width, cell_style: { size: 8, padding: 4 })
      end
    end.render
  end

  private

  def atleta?
    cadastro.is_a?(Atleta)
  end

  def associado
    atleta? ? pessoa.associado : cadastro
  end

  def foto_para_pdf
    StringIO.new(cadastro.foto.download) if cadastro.foto.attached?
  rescue ActiveStorage::FileNotFoundError
    nil
  end

  def date(value)
    I18n.l(value) if value
  end

  def contato
    [cadastro.celular, cadastro.whatsapp, associado&.celular, associado&.whatsapp].compact_blank.uniq.join(" / ")
  end

  def dados_do_atleta
    return [] unless atleta?

    registros = cadastro.atleta_federacoes.includes(:federacao).map do |registro|
      [registro.federacao&.nome, registro.numero].compact_blank.join(" – ")
    end.compact_blank.join(", ")
    [["Cartão Nacional de Saúde (SUS)", cadastro.numeroSus], ["Registro na federação / CB", registros]]
  end
end
