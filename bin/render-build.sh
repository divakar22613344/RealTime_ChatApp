#!/bin/bash
set -o errexit

echo "Installing dependencies..."
bundle install

echo "Creating database..."
bundle exec rails db:create 2>/dev/null || echo "Database already exists"

echo "Running migrations..."
bundle exec rails db:migrate

echo "Build complete!"
