ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end

module ActionDispatch
  class IntegrationTest
    # Helper method to create an access token for a user
    def create_access_token(user)
      Doorkeeper::AccessToken.create!(
        resource_owner_id: user.id,
        expires_in: 2.hours,
        scopes: ""
      )
    end

    # Helper method to add authorization header
    def auth_headers(token)
      { "Authorization" => "Bearer #{token.token}" }
    end
  end
end
