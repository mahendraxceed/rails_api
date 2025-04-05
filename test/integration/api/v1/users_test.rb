require "test_helper"

class Api::V1::UsersTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @regular_user = users(:regular_user)
    @admin_token = create_access_token(@admin)
    @user_token = create_access_token(@regular_user)
  end

  # Test GET /api/v1/users/me
  test "should get current user with valid token" do
    get me_api_v1_users_url, headers: auth_headers(@admin_token)

    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal @admin.id, json_response["id"]
    assert_equal @admin.email, json_response["email"]
    assert_equal @admin.name, json_response["name"]
    assert_equal "admin", json_response["role"]
  end

  test "should not get current user without token" do
    get me_api_v1_users_url

    assert_response :unauthorized
  end

  # Test GET /api/v1/users
  test "should list all users as admin" do
    get api_v1_users_url, headers: auth_headers(@admin_token)

    assert_response :success
    json_response = JSON.parse(response.body)
    assert_kind_of Array, json_response
    assert json_response.length >= 2
  end

  test "should list all users as regular user" do
    get api_v1_users_url, headers: auth_headers(@user_token)

    assert_response :success
    json_response = JSON.parse(response.body)
    assert_kind_of Array, json_response
  end

  # Test GET /api/v1/users/:id
  test "should show user by id" do
    get api_v1_user_url(@regular_user), headers: auth_headers(@admin_token)

    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal @regular_user.id, json_response["id"]
    assert_equal @regular_user.email, json_response["email"]
  end

  # Test POST /api/v1/users
  test "should create user as admin" do
    assert_difference("User.count", 1) do
      post api_v1_users_url,
        params: {
          user: {
            email: "newuser@test.com",
            name: "New User",
            password: "password123",
            password_confirmation: "password123",
            role: "user"
          }
        },
        headers: auth_headers(@admin_token),
        as: :json
    end

    assert_response :created
    json_response = JSON.parse(response.body)
    assert_equal "newuser@test.com", json_response["email"]
    assert_equal "New User", json_response["name"]
  end

  test "should not create user as regular user" do
    assert_no_difference("User.count") do
      post api_v1_users_url,
        params: {
          user: {
            email: "newuser@test.com",
            name: "New User",
            password: "password123",
            password_confirmation: "password123",
            role: "user"
          }
        },
        headers: auth_headers(@user_token),
        as: :json
    end

    assert_response :forbidden
  end

  test "should not create user with invalid data" do
    assert_no_difference("User.count") do
      post api_v1_users_url,
        params: {
          user: {
            email: "",
            name: "New User",
            password: "password123"
          }
        },
        headers: auth_headers(@admin_token),
        as: :json
    end

    assert_response :unprocessable_entity
    json_response = JSON.parse(response.body)
    assert_not_nil json_response["errors"]
  end

  # Test PATCH /api/v1/users/:id
  test "should update own profile as regular user" do
    patch api_v1_user_url(@regular_user),
      params: {
        user: {
          name: "Updated Name"
        }
      },
      headers: auth_headers(@user_token),
      as: :json

    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal "Updated Name", json_response["name"]
  end

  test "should not update other user as regular user" do
    patch api_v1_user_url(@admin),
      params: {
        user: {
          name: "Hacked Name"
        }
      },
      headers: auth_headers(@user_token),
      as: :json

    assert_response :forbidden
  end

  test "should update any user as admin" do
    patch api_v1_user_url(@regular_user),
      params: {
        user: {
          name: "Admin Updated Name"
        }
      },
      headers: auth_headers(@admin_token),
      as: :json

    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal "Admin Updated Name", json_response["name"]
  end

  # Test DELETE /api/v1/users/:id
  test "should delete user as admin" do
    user_to_delete = User.create!(
      email: "deleteme@test.com",
      name: "Delete Me",
      password: "password123",
      role: "user"
    )

    assert_difference("User.count", -1) do
      delete api_v1_user_url(user_to_delete), headers: auth_headers(@admin_token)
    end

    assert_response :no_content
  end

  test "should not delete user as regular user" do
    assert_no_difference("User.count") do
      delete api_v1_user_url(@admin), headers: auth_headers(@user_token)
    end

    assert_response :forbidden
  end
end