class FichaAtleta
  TITLE = "Ficha cadastral do atleta".freeze
  DATA_STATEMENT = "Declaro que as informações registradas são verdadeiras e estou ciente do tratamento dos dados para cadastro esportivo, inscrição em competições e federações, seguro, atendimento de emergência e prestação de contas.".freeze
  IMAGE_AUTHORIZATION = "Autorizo a captação e a veiculação da imagem do atleta em fotos e vídeos institucionais para divulgação das atividades esportivas e relatórios da entidade.".freeze
  SIGNATURES = ["Atleta (se maior de idade)", "Responsável legal", "Técnico / Coordenador de modalidade"].freeze

  attr_reader :atleta, :vinculos

  def initialize(atleta, vinculos)
    @atleta = atleta
    @pessoa = atleta.pessoa
    @vinculos = vinculos
  end

  def sections
    [
      ["Identificação e dados pessoais", [
        ["Nome completo", @pessoa.nome], ["Nome social", @pessoa.nomesocial],
        ["Data de nascimento", date(@pessoa.datanascimento)], ["Sexo", @pessoa.sexo],
        ["Estado civil", @pessoa.estado_civil], ["Naturalidade / UF", nil], ["Nacionalidade", nil],
        ["Filiação 1", @pessoa.mae], ["Filiação 2", @pessoa.pai]
      ]],
      ["Documentos", [
        ["CPF", @pessoa.cpf], ["RG", @pessoa.cinrg],
        ["Órgão expedidor / UF", @pessoa.orgaoemissor], ["Data de expedição", date(@pessoa.dataexpedicao)],
        ["Certidão de nascimento (termo / folha / livro)", nil],
        ["Cartão Nacional de Saúde (SUS)", atleta.numeroSus], ["Registro na federação / CB", registros]
      ]],
      ["Endereço, contatos e saúde", [
        ["CEP", nil], ["Logradouro", nil], ["Número / complemento", nil], ["Bairro", nil],
        ["Cidade / UF", nil], ["Telefone / WhatsApp", contato], ["E-mail", @pessoa.associado&.email],
        ["Contato de emergência (nome e telefone)", nil],
        ["Saúde, alergias ou medicação contínua (opcional)", nil]
      ]],
      ["Responsável legal (obrigatório para menores de 18 anos)", [
        ["Nome completo", nil], ["Grau de parentesco", nil], ["CPF do responsável", nil]
      ]]
    ]
  end

  def pdf
    Prawn::Document.new(page_size: "A4", margin: 32) do |pdf|
      top = pdf.cursor
      pdf.image Rails.root.join("app/assets/images/Logo2024.png").to_s, width: 37, at: [0, top]
      pdf.bounding_box([pdf.bounds.right - 52, top], width: 52, height: 68) do
        pdf.stroke_bounds
        pdf.move_down 27
        pdf.text "Foto 3x4", size: 8, align: :center
      end
      pdf.move_cursor_to(top)
      pdf.indent(49, 63) do
        pdf.text TITLE, size: 19, style: :bold, color: "194777"
        pdf.text "ASDERICEL · Emissão: #{date(Date.current)}", size: 10
      end
      pdf.move_cursor_to(top - 76)
      sections.each do |heading, fields|
        pdf.text heading, size: 10, style: :bold, color: "194777"
        pdf.move_down 3
        rows = fields.each_slice(2).map do |pair|
          pair.map { |label, value| PdfText.normalize("#{label}\n#{value}") }.fill("", pair.size...2)
        end
        pdf.table rows, width: pdf.bounds.width, cell_style: { size: 8, height: 26, padding: 3, border_color: "A6B4C2", overflow: :shrink_to_fit }
        pdf.move_down 7
      end
      pdf.text "Termo de ciência e autorizações", size: 10, style: :bold, color: "194777"
      pdf.move_down 4
      pdf.text "[  ] #{DATA_STATEMENT}", size: 8
      pdf.move_down 4
      pdf.text "[  ] #{IMAGE_AUTHORIZATION}", size: 8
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

  def date(value)
    I18n.l(value) if value
  end

  def contato
    atleta.celular.presence || atleta.whatsapp.presence || @pessoa.associado&.whatsapp.presence || @pessoa.associado&.celular
  end

  def registros
    atleta.atleta_federacoes.includes(:federacao).map do |registro|
      [registro.federacao&.nome, registro.numero].compact_blank.join(" – ")
    end.compact_blank.join(", ")
  end
end
