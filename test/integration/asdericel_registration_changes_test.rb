require "test_helper"
require "csv"
require "zip"

class AsdericelRegistrationChangesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  self.fixture_table_names = []

  setup do
    @admin = create_user("Administrador", "admin")
    @coodtec = create_user("Coordenador/Técnico", "tecnico")
    @externo = create_user("Externo", "externo")
    @sexo = Sexo.create!(nome: "Feminino")
    @estado = EstadoCivil.create!(nome: "Solteira")
    @pessoa = create_person("Mariana Teste", "01234567890")
    @outra_pessoa = create_person("Outra Pessoa", "12345678901")
    @atleta = Atleta.create!(pessoa: @pessoa, whatsapp: "(69) 90000-1234")
    @socia = Associado.create!(pessoa: @pessoa, ativo: true)
    Associado.create!(pessoa: @outra_pessoa, ativo: false)
    @modalidade = Modalidade.create!(nome: "Futsal")
    @categoria = Categoria.create!(nome: "Adulto", sexo: "Feminino")
    @funcao = Funcao.create!(nome: "Atleta")
    @vinculo = Vinculo.create!(pessoa: @pessoa, modalidade: @modalidade, categoria: @categoria, funcao: @funcao)
  end

  test "public pages stay open and private requests require sign-in" do
    get root_path
    assert_response :success
    get associados_relatorios_path(format: :xlsx)
    assert_response :unauthorized
    get atletas_path
    assert_redirected_to new_user_session_url
  end

  test "coordinator and external publisher only access their sections" do
    sign_in @coodtec
    get atletas_path
    assert_response :success
    assert_select 'a[href=?]', users_path, count: 0
    get associados_path
    assert_response :forbidden
    post user_registration_path, params: { user: { nome: "Sem acesso" } }
    assert_response :forbidden
    sign_out @coodtec

    sign_in @externo
    get noticias_path
    assert_response :success
    get atletas_path
    assert_response :forbidden
    get associados_relatorios_path(format: :pdf)
    assert_response :forbidden
  end

  test "editing own account cannot promote its type" do
    sign_in @externo
    patch user_registration_path, params: {
      user: { current_password: "teste-seguro-123", role_id: @admin.role_id, nome: "Autor atualizado" }
    }
    assert_equal "Autor atualizado", @externo.reload.nome
    assert_equal :externo, @externo.role.access_type
  end

  test "associated registration persists civil status and keeps known name optional" do
    sign_in @admin
    outro_estado = EstadoCivil.create!(nome: "Casada")
    patch associado_path(@socia), params: {
      associado: { pessoa_attributes: { id: @pessoa.id, estado_civil_id: outro_estado.id, nomeconhecido: "" } }
    }
    assert_redirected_to associados_path
    assert_equal outro_estado, @pessoa.reload.estado_civil
    get edit_associado_path(@socia)
    assert_select "label", text: "Nome conhecido (opcional)"
  end

  test "deactivated link stays visible and a standalone person cannot be linked" do
    sign_in @admin
    assert_no_difference("Vinculo.count") { delete vinculo_path(@vinculo) }
    assert_redirected_to vinculos_path
    assert_not @vinculo.reload.ativo?
    get vinculos_path
    assert_select "td", text: "Inativo"

    avulsa = create_person("Sem cadastro esportivo", "23456789012")
    assert_no_difference("Vinculo.count") do
      post vinculos_path, params: {
        vinculo: { pessoa_id: avulsa.id, modalidade_id: @modalidade.id, categoria_id: @categoria.id, funcao_id: @funcao.id }
      }
    end
    assert_response :unprocessable_entity
  end

  test "legacy dirigentes are read-only" do
    sign_in @admin
    id = Dirigente.insert_all!([{ pessoa_id: @pessoa.id, cref: "CREF de teste" }], returning: %w[id]).first.fetch("id")
    get dirigentes_path
    assert_response :success
    assert_select 'a[href=?]', dirigente_path(id)
    get dirigente_path(id)
    assert_response :success
    assert_select "fieldset[disabled]"
    assert_raises(ActionController::RoutingError) do
      Rails.application.routes.recognize_path("/dirigentes", method: :post)
    end
  end

  test "athlete updates preserve federations unless explicitly removed" do
    sign_in @coodtec
    federacao = Federacao.create!(nome: "Federação de teste")
    registro = @atleta.atleta_federacoes.create!(federacao: federacao, numero: "123")

    patch atleta_path(@atleta), params: { atleta: { whatsapp: "(69) 90000-5678" } }
    assert_redirected_to atletas_path
    assert_equal [registro.id], @atleta.reload.atleta_federacoes.ids

    patch atleta_path(@atleta), params: {
      atleta: { atleta_federacoes_attributes: { "0" => { id: registro.id, _destroy: "1" } } }
    }
    assert_redirected_to atletas_path
    assert_empty @atleta.reload.atleta_federacoes
  end

  test "associated report counts matching records and downloads real PDF and Excel files" do
    sign_in @admin
    get associados_relatorios_path
    assert_response :success
    assert_select "dt", text: "Ativos"
    assert_select "dt", text: "Inativos"
    assert_select "tbody tr", count: 2

    filters = { ativo_eq: "true" }
    get associados_relatorios_path(format: :csv), params: { q: filters }
    assert_equal ["Mariana Teste"], CSV.parse(response.body, headers: true).map { |row| row["Nome"] }

    get associados_relatorios_path(format: :xlsx), params: { q: filters }
    assert_response :success
    assert_equal Mime[:xlsx].to_s, response.media_type
    Zip::File.open_buffer(response.body) do |zip|
      xml = zip.read("xl/worksheets/sheet1.xml")
      assert_includes xml, "01234567890"
      assert_not_includes xml, "Outra Pessoa"
    end

    get associados_relatorios_path(format: :pdf), params: { q: filters }
    assert_response :success
    assert_equal "application/pdf", response.media_type
    assert response.body.start_with?("%PDF-")
  end

  test "modalidade, categoria and funcao filters also apply to the download" do
    sign_in @admin
    Vinculo.create!(pessoa: @outra_pessoa, modalidade: Modalidade.create!(nome: "Atletismo"),
      categoria: Categoria.create!(nome: "Juvenil", sexo: "Feminino"), funcao: Funcao.create!(nome: "Técnico"))
    filters = { modalidade_id_eq: @modalidade.id, categoria_id_eq: @categoria.id, funcao_id_eq: @funcao.id }
    get atletas_tecnicos_relatorios_path(format: :csv), params: { q: filters }
    assert_response :success
    assert_equal ["Mariana Teste"], CSV.parse(response.body, headers: true).map { |row| row["Pessoa"] }
  end

  test "athlete form is printable and available as a PDF download" do
    sign_in @coodtec
    get ficha_atleta_path(@atleta)
    assert_response :success
    assert_select "h1", text: "Ficha cadastral do atleta"
    assert_select "a[href=?]", ficha_atleta_path(@atleta, format: :pdf), text: "Baixar PDF"
    get ficha_atleta_path(@atleta, format: :pdf)
    assert_response :success
    assert_match(/attachment.*ficha-atleta-/, response.headers["Content-Disposition"])
    assert response.body.start_with?("%PDF-")
  end

  private

  def create_user(role, identifier)
    cpf = (100_000_000 + User.count).to_s.rjust(11, "0")
    User.create!(nome: identifier, email: "#{identifier}@example.test", cpf: cpf,
      password: "teste-seguro-123", role: Role.find_or_create_by!(nome: role))
  end

  def create_person(name, cpf)
    Pessoa.create!(nome: name, cpf: cpf, sexo: @sexo, estado_civil: @estado)
  end
end
