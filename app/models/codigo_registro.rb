module CodigoRegistro
  def self.formatar(prefixo, id)
    format("%s-%03d", prefixo, id) if id
  end

  def self.expressao(id, prefixo)
    texto = Arel::Nodes::InfixOperation.new("::", id, Arel.sql("text"))
    tamanho = Arel::Nodes::NamedFunction.new("LENGTH", [texto])
    largura = Arel::Nodes::NamedFunction.new("GREATEST", [Arel::Nodes.build_quoted(3), tamanho])
    numero = Arel::Nodes::NamedFunction.new("LPAD", [texto, largura, Arel::Nodes.build_quoted("0")])
    Arel::Nodes::NamedFunction.new("CONCAT", [prefixo, Arel::Nodes.build_quoted("-"), numero])
  end
end
