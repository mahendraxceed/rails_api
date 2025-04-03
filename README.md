# Rails API with Doorkeeper & Devise

A Rails 8 API-only application with OAuth2 authentication using Doorkeeper and Devise.

## Features

- **Rails 8.0.2** - Latest Rails version configured as API-only
- **Devise** - User authentication
- **Doorkeeper** - OAuth2 provider
- **MySQL** - Database
- **Password Grant Flow** - Direct username/password authentication
- **Refresh Tokens** - Automatic token refresh support
- **User Roles** - Admin and User roles using enum

## Requirements

- Ruby 3.x
- MySQL
- Rails 8.0.2

## Setup

### 1. Install Dependencies

```bash
bundle install
```

### 2. Database Setup

Configure your database credentials in `config/database.yml`, then run:

```bash
rails db:create
rails db:migrate
rails db:seed
```

The seed file creates:
- Admin user: `admin@example.com` / `password123`
- OAuth application for API access

### 3. Start Server

```bash
rails server
```

## API Usage

### Authentication

#### Get Access Token

```bash
POST /oauth/token
Content-Type: application/x-www-form-urlencoded

grant_type=password&username=admin@example.com&password=password123
```

**Response:**
```json
{
  "access_token": "...",
  "token_type": "Bearer",
  "expires_in": 86400,
  "refresh_token": "...",
  "created_at": 1234567890
}
```

#### Refresh Token

```bash
POST /oauth/token
Content-Type: application/x-www-form-urlencoded

grant_type=refresh_token&refresh_token=YOUR_REFRESH_TOKEN
```

#### Use Access Token

Include the access token in the Authorization header:

```bash
GET /api/your_endpoint
Authorization: Bearer YOUR_ACCESS_TOKEN
```

#### Revoke Token

```bash
POST /oauth/revoke
Content-Type: application/x-www-form-urlencoded

token=YOUR_ACCESS_TOKEN
```

## Configuration

### Doorkeeper Settings

Located in `config/initializers/doorkeeper.rb`:

- **Grant Flow**: Password (Resource Owner Password Credentials)
- **Token Expiration**: 24 hours
- **Refresh Tokens**: Enabled
- **Client Authentication**: Skipped for password grant
- **API Mode**: Enabled

### User Model

Users have the following attributes:
- `email` - Unique identifier for authentication
- `name` - User's display name
- `role` - Enum with values: `user` (default), `admin`
- `password` - Encrypted with bcrypt via Devise

**Role Methods:**
```ruby
user.admin?  # Check if admin
user.user?   # Check if regular user
user.admin!  # Set role to admin
user.user!   # Set role to user
```

## Project Structure

```
app/
├── models/
│   └── user.rb              # User model with Devise & roles
config/
├── initializers/
│   ├── devise.rb            # Devise configuration
│   └── doorkeeper.rb        # Doorkeeper OAuth2 configuration
└── database.yml             # Database configuration
db/
├── migrate/
│   ├── *_devise_create_users.rb
│   ├── *_create_doorkeeper_tables.rb
│   └── *_add_name_and_role_to_users.rb
└── seeds.rb                 # Admin user & OAuth app seeds
```

## Security Notes

- Password grant flow is enabled for simplicity but has security considerations
- Use HTTPS in production
- Access tokens expire after 24 hours
- Refresh tokens are available for seamless re-authentication
- Passwords are encrypted using bcrypt

## Development

### Create New User

```ruby
User.create!(
  email: "user@example.com",
  name: "John Doe",
  password: "password123",
  password_confirmation: "password123",
  role: :user
)
```

### Check OAuth Applications

```ruby
Doorkeeper::Application.all
```

### Check Access Tokens

```ruby
Doorkeeper::AccessToken.all
```

## License

This project is available as open source under the terms of the MIT License.
