require "test_helper"

class RelatoriosControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get relatorios_url
    assert_response :success
  end

  test "should get associados" do
    get associados_relatorios_url
    assert_response :success
  end

  test "should get atletas_tecnicos" do
    get atletas_tecnicos_relatorios_url
    assert_response :success
  end
end
