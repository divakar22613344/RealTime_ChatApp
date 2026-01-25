#!/bin/bash
set -o errexit

bundle install
bundle exec rails db:create db:migrate
