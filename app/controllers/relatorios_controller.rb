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
    campos_vinculo = %i[pessoa_nome_or_pessoa_cpf_cont modalidade_id_eq categoria_id_eq funcao_id_eq ativo_eq]
    @filters = report_filters(*campos_vinculo, :camisa_id_eq, :calca_id_eq)
    @q = Vinculo.ransack(@filters.slice(*campos_vinculo.map(&:to_s)))
    @report = RelatorioAtletasTecnicos.new(@q.result, @filters).relatorio
    respond_with_report("atletas-tecnicos-por-categoria")
  end

  def eventos
    @filters = report_filters(:nome_or_evento_serie_codigo_cont)
    @q = Evento.ransack(@filters)
    eventos = @q.result.includes(:evento_serie, participacoes_eventos: %i[equipe categoria]).order(:datainicio, :id)
    rows = eventos.flat_map do |evento|
      periodo = [evento.datainicio, evento.datafim].compact.map { |data| format_date(data.to_date) }.uniq.join(" a ")
      participacoes = evento.participacoes_eventos.presence || [nil]
      participacoes.map do |participacao|
        [
          evento.codigo, evento.nome, evento.edicacao, participacao&.categoria&.nome_exibicao,
          participacao&.equipe&.rotulo, periodo, evento.promotor, evento.local, participacao&.classificacao
        ]
      end
    end
    @report = TabularReport.new(
      title: "Relatório de eventos",
      headers: ["Código", "Evento", "Edição", "Categoria", "Equipe", "Período", "Promotor", "Local", "Classificação"],
      rows: rows
    )
    respond_with_report("relatorio-eventos")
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
