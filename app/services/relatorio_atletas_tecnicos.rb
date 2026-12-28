class RelatorioAtletasTecnicos
  def initialize(vinculos, filtros)
    @vinculos = vinculos
    @filtros = filtros
  end

  def relatorio
    atletas = Atleta.all
    atletas = atletas.where(camisa_id: @filtros["camisa_id_eq"]) if @filtros["camisa_id_eq"].present?
    atletas = atletas.where(calca_id: @filtros["calca_id_eq"]) if @filtros["calca_id_eq"].present?
    vinculos = @vinculos
    if @filtros.values_at("camisa_id_eq", "calca_id_eq").any?(&:present?)
      vinculos = vinculos.where(pessoa_id: atletas.select(:pessoa_id))
    end
    vinculos = vinculos.includes(:pessoa, :modalidade, :categoria, :funcao, :federacao).order(:id).to_a
    uniformes = atletas.where(pessoa_id: vinculos.map(&:pessoa_id)).includes(:camisa, :calca).group_by(&:pessoa_id)

    linhas = vinculos.map do |vinculo|
      [
        vinculo.pessoa&.nome, vinculo.pessoa&.cpf, vinculo.modalidade&.nome, vinculo.categoria&.nome_exibicao,
        vinculo.funcao&.nome, vinculo.federacao&.nome, vinculo.ativo? ? "Ativo" : "Inativo",
        *tamanhos(uniformes.fetch(vinculo.pessoa_id, []))
      ]
    end
    linhas.concat(linhas_sem_vinculo(atletas)) if incluir_sem_vinculo?

    TabularReport.new(
      title: "Atletas, técnicos e demais funções por categoria",
      headers: ["Pessoa", "CPF", "Modalidade", "Categoria", "Função", "Federação", "Situação", "Camisa", "Calça"],
      rows: linhas
    )
  end

  private

  def tamanhos(atletas)
    %i[camisa calca].map { |tipo| atletas.filter_map { |atleta| atleta.public_send(tipo)&.numero }.uniq.sort.join(", ") }
  end

  def incluir_sem_vinculo?
    @filtros.values_at("modalidade_id_eq", "categoria_id_eq", "funcao_id_eq", "ativo_eq").none?(&:present?)
  end

  def linhas_sem_vinculo(atletas)
    atletas = atletas.ransack(@filtros.slice("pessoa_nome_or_pessoa_cpf_cont")).result
      .joins(:pessoa).where.not(pessoa_id: Vinculo.where.not(pessoa_id: nil).select(:pessoa_id))
      .includes(:pessoa, :camisa, :calca).order(:id)
    atletas.group_by(&:pessoa_id).values.map do |registros|
      pessoa = registros.first.pessoa
      [pessoa.nome, pessoa.cpf, nil, nil, "Atleta", nil, "Sem vínculo", *tamanhos(registros)]
    end
  end
end
