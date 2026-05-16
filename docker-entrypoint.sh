#!/bin/bash
set -e

bundle install --quiet
bundle exec rails db:prepare

exec "$@"
