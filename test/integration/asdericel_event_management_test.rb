require "test_helper"
require "tempfile"
require "csv"

class AsdericelEventManagementTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  self.fixture_table_names = []

  setup do
    role = Role.find_or_create_by!(nome: "Administrador")
    @admin = User.create!(nome: "Admin de eventos", email: "eventos-admin@example.test", cpf: "00000000071",
      password: "teste-seguro-380", role: role)
    sign_in @admin
    @sexo = Sexo.create!(nome: "Feminino")
    @civil = EstadoCivil.create!(nome: "Solteiro")
    @atleta = Atleta.create!(pessoa: pessoa("Atleta Teste", "01234567890"), celular: "69912345678")
    @equipe = Equipe.create!(nome: "Basquete Infantil", prefixo_codigo: "bif",
      modalidade: Modalidade.create!(nome: "Basquete"), categoria: Categoria.create!(nome: "Infantil Feminino"))
    @evento = Evento.create!(nome: "Copa ASD", edicacao: "I")
  end

  test "event editions reuse a code and can be found from the events tab" do
    post eventos_path, params: { evento: { evento_serie_id: @evento.evento_serie_id, edicacao: "II" } }
    assert_redirected_to eventos_path
    edicao = @evento.evento_serie.eventos.find_by!(edicacao: "II")
    assert_equal @evento.codigo, edicao.codigo

    get eventos_path, params: { q: { nome_or_evento_serie_codigo_cont: @evento.codigo } }
    assert_response :success
    assert_select "tbody tr", count: 2
    assert_select "nav[aria-label='Gerenciamento de Eventos'] a strong", text: "Vincular Eventos"
    assert_select "nav[aria-label='Gerenciamento de Eventos'] a[aria-current=page] strong", text: "Eventos"
  end

  test "a participation records athletes and technical staff and preserves the roster" do
    tecnico = Associado.create!(pessoa: pessoa("Treinador Teste", "01234567891"))
    vinculo = Vinculo.create!(pessoa: tecnico.pessoa, modalidade: @equipe.modalidade, categoria: @equipe.categoria,
      funcao: Funcao.find_or_create_by!(nome: "Técnico"))
    post associar_atletas_equipe_path(@equipe), params: { atleta_id: @atleta.id }
    assert_redirected_to atletas_equipe_path(@equipe)
    post adicionar_comissao_equipe_path(@equipe), params: { vinculo_id: vinculo.id }
    assert_redirected_to atletas_equipe_path(@equipe)

    post participacoes_eventos_path, params: {
      participacao_evento: { evento_id: @evento.id, equipe_id: @equipe.id, classificacao: "2º lugar" }
    }
    registro = ParticipacaoEvento.find_by!(evento: @evento, equipe: @equipe)
    assert_redirected_to participacao_evento_path(registro)
    assert_equal @equipe.categoria, registro.categoria
    assert_equal ["Atleta Teste", "Treinador Teste"], registro.elenco.map { |membro| membro.fetch("nome") }

    inscricao = @equipe.equipe_comissoes.first
    assert_no_difference("EquipeComissao.with_deleted.count") do
      delete remover_comissao_equipe_path(@equipe), params: { comissao_id: inscricao.id }
    end
    assert_nil @equipe.equipe_comissoes.find_by(id: inscricao.id)
    patch participacao_evento_path(registro), params: { participacao_evento: { classificacao: "1º lugar" } }
    assert_equal 2, registro.reload.elenco.size
    assert_no_difference("EquipeComissao.with_deleted.count") do
      post adicionar_comissao_equipe_path(@equipe), params: { vinculo_id: vinculo.id }
    end
    assert_equal inscricao.id, @equipe.equipe_comissoes.first.id
    get atletas_equipe_path(@equipe)
    assert_response :success
    assert_select "a[href=?]", new_participacao_evento_path(equipe_id: @equipe.id), text: "Vincular a evento"
    get participacoes_eventos_path
    assert_select "thead th", text: "Ações"
    assert_select "tbody button[data-bs-toggle=dropdown]"
    get eventos_relatorios_path(format: :csv), params: { q: { nome_or_evento_serie_codigo_cont: @evento.codigo } }
    assert_response :success
    linha = CSV.parse(response.body, headers: true).first
    assert_equal "1º lugar", linha["Classificação"]
    assert_equal @evento.codigo, linha["Código"]
  end

  test "the athlete list searches by code and the report includes unlinked athletes" do
    get atletas_path, params: { q: { codigo_or_pessoa_nome_or_pessoa_cpf_cont: @atleta.codigo } }
    assert_response :success
    assert_select "tbody td", text: @atleta.codigo

    get atletas_tecnicos_relatorios_path(format: :csv)
    assert_response :success
    linha = CSV.parse(response.body, headers: true).find { |row| row["CPF"] == "01234567890" }
    assert_equal "Sem vínculo", linha["Situação"]
    assert_not_includes linha.headers, "Sexo"
  end

  test "an authorized user can upload and download an athlete's signed form" do
    ficha = Prawn::Document.new { |pdf| pdf.text("Ficha de teste") }.render
    Tempfile.create(["ficha-teste", ".pdf"]) do |pdf|
      pdf.binmode
      pdf.write(ficha)
      pdf.flush
      arquivo = Rack::Test::UploadedFile.new(pdf.path, "application/pdf", true)
      patch atleta_path(@atleta), params: { atleta: { ficha_assinada: arquivo } }
    end
    assert_redirected_to atletas_path
    assert @atleta.reload.ficha_assinada.attached?

    get ficha_assinada_atleta_path(@atleta)
    assert_response :success
    assert_equal ficha, response.body.b

    imagem = Rails.root.join("app/assets/images/Logo2024.png")
    arquivo = Rack::Test::UploadedFile.new(imagem.to_s, "image/png")
    patch atleta_path(@atleta), params: { atleta: { ficha_assinada: arquivo } }
    assert_response :unprocessable_entity
    assert_equal ficha, @atleta.reload.ficha_assinada.download
    sign_out @admin
    get ficha_assinada_atleta_path(@atleta)
    assert_redirected_to new_user_session_path
  end

  private

  def pessoa(nome, cpf)
    Pessoa.create!(nome: nome, cpf: cpf, sexo: @sexo, estado_civil: @civil)
  end
end
