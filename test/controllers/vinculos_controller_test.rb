require "test_helper"

class VinculosControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get vinculos_url
    assert_response :success
  end
end
