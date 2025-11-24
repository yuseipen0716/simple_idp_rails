require "test_helper"

class SamlControllerTest < ActionDispatch::IntegrationTest
  test "should get metadata" do
    get saml_metadata_url
    assert_response :success
  end

  test "should get sso" do
    get saml_sso_url
    assert_response :success
  end
end
