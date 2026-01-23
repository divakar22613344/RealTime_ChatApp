# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
names = ["Jane", "Bob", "Beast"]

# Create 3 Users
3.times do |i|    
    created_user = User.find_or_create_by!(
        email: "user#{i+2}@com"
    ) do |user|
        user.name = names[i]
        user.password = "password"
        user.password_confirmation = "password"
    end
    puts "Created User: #{names[i]}"
    User.first.added_users << created_user unless User.first.added_users.include?(created_user)
    puts "User #{names[i]} has been added to Arcadia"
end

# Create 3 Groups
3.times do |i|
    created_group = Group.find_or_create_by!(
        name: "Group#{i}"
    ) do |group|
        group.admin_id = User.first.id
    end
    puts "Created Group: Group#{i}"
    User.first.added_groups << created_group unless User.first.added_groups.include?(created_group)
    puts "Group#{i} has been added to Arcadia"
end