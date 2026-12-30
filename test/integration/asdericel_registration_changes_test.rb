require "test_helper"
require "csv"
require "tempfile"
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

  test "associated and athlete registrations accept an optional sports nickname" do
    sign_in @admin
    @pessoa.update!(nomeconhecido: "Valor legado")
    outro_estado = EstadoCivil.create!(nome: "Casada")
    patch associado_path(@socia), params: {
      associado: { pessoa_attributes: { id: @pessoa.id, estado_civil_id: outro_estado.id, nomeconhecido: "Mari" } }
    }
    assert_redirected_to associados_path
    assert_equal outro_estado, @pessoa.reload.estado_civil
    assert_equal "Mari", @pessoa.nomeconhecido
    get edit_associado_path(@socia)
    assert_select 'label', text: "Apelido/Nome Esportivo"
    assert_select 'input[name="associado[pessoa_attributes][nomeconhecido]"][required]', count: 0

    patch atleta_path(@atleta), params: { atleta: { pessoa_attributes: { id: @pessoa.id, nomeconhecido: "" } } }
    assert_redirected_to atletas_path
    assert @pessoa.reload.nomeconhecido.blank?
  end

  test "submitting an empty associated registration renders validation errors without creating records" do
    sign_in @admin
    [{}, { associado: {} }, { associado: { pessoa_attributes: { nome: "", cpf: "", sexo_id: "", estado_civil_id: "" } } }].each do |payload|
      assert_no_difference(["Associado.count", "Pessoa.count"]) do
        post associados_path, params: payload
      end
      assert_response :unprocessable_entity
      assert_select ".alert" do
        assert_select "li", text: /CPF/i
        assert_select "li", text: /nome/i
      end
      assert_select 'input[name="associado[pessoa_attributes][nome]"]'
    end
  end

  test "the associated actions menu inactivates the existing registration" do
    sign_in @admin
    get associados_path
    assert_select "tbody button[data-bs-toggle=dropdown]"
    assert_select "form[action=?] button", inativar_associado_path(@socia), text: "Inativar"
    assert_no_difference("Associado.with_deleted.count") { patch inativar_associado_path(@socia) }
    assert_redirected_to associados_path
    assert_not @socia.reload.ativo?
    assert_nil @socia.deleted_at
    get associados_path
    assert_select "tbody td", text: "Inativo"
  end

  test "archiving news retains the record and its attachment and removes the public page" do
    sign_in @admin
    noticia = Noticia.create!(titulo: "Notícia de teste", conteudo: "Texto", categoria: "FUTSAL",
      data_publicacao: Date.current)
    File.open(Rails.root.join("app/assets/images/Logo2024.png"), "rb") do |photo|
      noticia.imagem_upload.attach(io: photo, filename: "logo.png", content_type: "image/png")
    end

    assert_no_difference(["Noticia.with_deleted.count", "ActiveStorage::Attachment.count"]) do
      delete noticia_path(noticia)
    end
    assert_redirected_to noticias_path
    assert_nil Noticia.find_by(id: noticia.id)
    assert Noticia.with_deleted.find(noticia.id).imagem_upload.attached?
    get noticia_publico_path(noticia)
    assert_response :not_found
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

  test "a sports leader can print a form with photo and terms and authorized staff can access documents" do
    sign_in @admin
    @vinculo.update!(funcao: Funcao.create!(nome: "Técnico"))
    @pessoa.update!(datanascimento: Date.new(1990, 9, 15))
    img = Rails.root.join("app/assets/images/simbolo.png")
    Tempfile.create(["arquivo-teste", ".pdf"]) do |pdf|
      pdf.binmode
      pdf.write(Prawn::Document.new { |doc| doc.text("Documento de teste") }.render)
      pdf.flush
      params = {
        foto: Rack::Test::UploadedFile.new(img.to_s, "image/png", true),
        atestado_medico: Rack::Test::UploadedFile.new(pdf.path, "application/pdf", true),
        documento_identificacao: Rack::Test::UploadedFile.new(pdf.path, "application/pdf", true),
        ficha_assinada: Rack::Test::UploadedFile.new(pdf.path, "application/pdf", true),
        informacoes_saude: "Informações de saúde do teste.",
        pessoa_attributes: { id: @pessoa.id, nomeconhecido: "Mari" }
      }
      patch associado_path(@socia), params: { associado: params }
    end
    assert_redirected_to associados_path
    assert AnexosCadastrais::CAMPOS.keys.all? { |campo| @socia.reload.public_send(campo).attached? }

    get ficha_associado_path(@socia)
    assert_response :success
    assert_select "h1", text: /dirigente esportivo/
    assert_select "h2", text: "Termo de ciência e autorizações"
    assert_select "img[src=?]", anexo_associado_path(@socia, campo: :foto)
    assert_select ".valor", text: "15/09/1990"
    assert_select ".valor", text: "Mari"
    assert_select ".valor", text: "Informações de saúde do teste."

    get ficha_associado_path(@socia, format: :pdf)
    assert_response :success
    assert_match(%r{/I2 \d+ 0 R}, response.body.b)

    get anexo_associado_path(@socia, campo: :atestado_medico)
    assert_response :success
    assert_equal "application/pdf", response.media_type
    assert_match(/attachment/, response.headers["Content-Disposition"])
    assert_match(/no-store/, response.headers["Cache-Control"])
    get anexo_associado_path(@socia, campo: :pessoa)
    assert_response :not_found

    sign_out @admin
    get anexo_associado_path(@socia, campo: :foto)
    assert_redirected_to new_user_session_path
    sign_in @coodtec
    get anexo_associado_path(@socia, campo: :atestado_medico)
    assert_response :forbidden
  end

  test "creates links for multiple modalities in the same submission" do
    sign_in @admin
    outra_modalidade = Modalidade.create!(nome: "Vôlei")
    get new_vinculo_path
    assert_select 'input[type=checkbox][name="vinculo[modalidade_ids][]"]'
    assert_difference("Vinculo.count", 2) do
      post vinculos_path, params: { vinculo: { pessoa_id: @outra_pessoa.id, categoria_id: @categoria.id,
        funcao_id: @funcao.id, modalidade_ids: ["", @modalidade.id, outra_modalidade.id, @modalidade.id] } }
      assert_redirected_to vinculos_path
    end
    assert_equal [@modalidade.id, outra_modalidade.id].sort, @outra_pessoa.vinculos.pluck(:modalidade_id).sort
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
