require "test_helper"

class OAuthTokenTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @regular_user = users(:regular_user)
  end

  test "should get access token with valid credentials" do
    post oauth_token_url, params: {
      grant_type: "password",
      username: @admin.email,
      password: "password123"
    }

    assert_response :success
    json_response = JSON.parse(response.body)
    assert_not_nil json_response["access_token"]
    assert_not_nil json_response["refresh_token"]
    assert_equal "Bearer", json_response["token_type"]
    assert_equal 86400, json_response["expires_in"]
  end

  test "should not get access token with invalid credentials" do
    post oauth_token_url, params: {
      grant_type: "password",
      username: @admin.email,
      password: "wrong_password"
    }

    assert_response :bad_request
    json_response = JSON.parse(response.body)
    assert_equal "invalid_grant", json_response["error"]
  end

  test "should refresh access token with valid refresh token" do
    # First get an access token
    post oauth_token_url, params: {
      grant_type: "password",
      username: @admin.email,
      password: "password123"
    }

    json_response = JSON.parse(response.body)
    refresh_token = json_response["refresh_token"]

    # Now refresh the token
    post oauth_token_url, params: {
      grant_type: "refresh_token",
      refresh_token: refresh_token
    }

    assert_response :success
    json_response = JSON.parse(response.body)
    assert_not_nil json_response["access_token"]
    assert_not_nil json_response["refresh_token"]
  end

  test "should revoke access token" do
    # First get an access token
    post oauth_token_url, params: {
      grant_type: "password",
      username: @admin.email,
      password: "password123"
    }

    json_response = JSON.parse(response.body)
    access_token = json_response["access_token"]

    # Revoke the token
    post oauth_revoke_url, params: { token: access_token }

    assert_response :success

    # Try to use the revoked token
    get api_v1_users_url, headers: { "Authorization" => "Bearer #{access_token}" }
    assert_response :unauthorized
  end
end