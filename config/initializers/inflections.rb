
ActiveSupport::Inflector.inflections(:en) do |inflect|
  inflect.irregular "pais",   "paises"
  inflect.irregular "atleta", "atletas"
  inflect.irregular "federacao", "federacoes"
  inflect.irregular "categoria", "categorias"
  inflect.irregular "responsavel", "responsaveis"
  inflect.irregular "funcao", "funcoes"
  inflect.irregular "estado_civil", "estados_civis"
  inflect.irregular "atleta_equipe", "atleta_equipes"
  inflect.irregular "participacao_evento", "participacoes_eventos"
  inflect.irregular "noticia", "noticias"
end
