class RelatoriosController < ApplicationController
  before_action :expires_now

  def index
  end

  def associados
    @filters = report_filters(:pessoa_nome_or_pessoa_cpf_cont, :ativo_eq)
    @q = Associado.ransack(@filters)
    associados = @q.result.includes(pessoa: :estado_civil).order(:id).to_a
    ativos = associados.count(&:ativo?)
    @report = TabularReport.new(
      title: "Relação geral de associados",
      headers: ["Nome", "CPF", "Tipo de sócio", "WhatsApp", "Estado civil", "Data de cadastro", "Situação"],
      rows: associados.map do |associado|
        pessoa = associado.pessoa
        [
          pessoa&.nome, pessoa&.cpf, associado.tipo_socio, associado.whatsapp,
          pessoa&.estado_civil&.to_s, format_date(associado.data_cadastro || associado.created_at&.to_date),
          associado.ativo? ? "Ativo" : "Inativo"
        ]
      end,
      totals: { "Ativos" => ativos, "Inativos" => associados.size - ativos }
    )
    respond_with_report("relacao-associados")
  end

  def atletas_tecnicos
    @filters = report_filters(:pessoa_nome_or_pessoa_cpf_cont, :modalidade_id_eq, :categoria_id_eq, :funcao_id_eq, :ativo_eq)
    @q = Vinculo.ransack(@filters)
    vinculos = @q.result.includes(:modalidade, :categoria, :sexo, :funcao, :federacao, pessoa: :sexo).order(:id)
    @report = TabularReport.new(
      title: "Atletas, técnicos e demais funções por categoria",
      headers: ["Pessoa", "CPF", "Modalidade", "Categoria", "Sexo", "Função", "Federação", "Situação"],
      rows: vinculos.map do |vinculo|
        pessoa = vinculo.pessoa
        [
          pessoa&.nome, pessoa&.cpf, vinculo.modalidade&.nome, vinculo.categoria&.nome,
          (vinculo.sexo || pessoa&.sexo)&.nome, vinculo.funcao&.nome, vinculo.federacao&.nome,
          vinculo.ativo? ? "Ativo" : "Inativo"
        ]
      end
    )
    respond_with_report("atletas-tecnicos-por-categoria")
  end

  private

  def report_filters(*allowed)
    query = params[:q]
    query.is_a?(ActionController::Parameters) ? query.permit(*allowed).to_h : {}
  end

  def format_date(date)
    I18n.l(date) if date
  end

  def respond_with_report(filename)
    respond_to do |format|
      format.html
      format.csv { download_report(@report.csv, filename, :csv) }
      format.pdf { download_report(@report.pdf, filename, :pdf) }
      format.xlsx { download_report(@report.xlsx, filename, :xlsx) }
    end
  end

  def download_report(content, filename, extension)
    send_data content, filename: "#{filename}-#{Date.current}.#{extension}",
      type: Mime[extension].to_s, disposition: "attachment"
  end
end
