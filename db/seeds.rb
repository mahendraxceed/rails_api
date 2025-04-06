# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create admin user
admin = User.find_or_create_by!(email: "admin@example.com") do |user|
  user.name = "Admin User"
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = :admin
end

puts "Admin user created:"
puts "  Email: #{admin.email}"
puts "  Password: password123"

# Create OAuth application
app = Doorkeeper::Application.find_or_create_by!(name: "Mobile App") do |application|
  application.redirect_uri = ""
  application.scopes = ""
  application.confidential = false
end

puts "\nOAuth Application created:"
puts "  Name: #{app.name}"
puts "  UID: #{app.uid}"
puts "  Secret: #{app.secret}"
puts "\nYou can use these credentials to obtain access tokens via password grant flow."
