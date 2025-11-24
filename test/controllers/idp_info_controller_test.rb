require "test_helper"

class IdpInfoControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get idp_info_index_url
    assert_response :success
  end
end
