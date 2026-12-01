#!/bin/bash

# Declare site in YAML, as documented here: https://help.alwaysdata.com/en/docs/development/marketplace/build-application-script/
# site:
#     type: nodejs
#     working_directory: '{INSTALL_PATH_RELATIVE}'
#     command: 'node --no-experimental-webstorage backend'
#     nodejs_version: '26'
# database:
#     type: postgresql
#     extensions: |
#         ltree
#         pg_trgm
# requirements:
#     disk: 450
# form:
#     email:
#         type: email
#         label:
#             en: Email
#             fr: Email
#         max_length: 255

set -e

export WIKIJS_VERSION=3.7.0

# https://docs.js.wiki/setup/requirements
# https://docs.js.wiki/setup/installation#install-on-host

# Download


wget --no-hsts https://github.com/requarks/wiki/releases/download/$WIKIJS_VERSION/wiki-js.tar.gz

tar xzf wiki-js.tar.gz -C .
rm wiki-js.tar.gz

cd backend
npm ci --omit=dev
cd ..

# Configuration
cat << EOF > config.yml
# https://docs.js.wiki/setup/config
port: $PORT
bindIP: ''

db:
  type: postgres
  host: $DATABASE_HOST
  port: 5432
  user: $DATABASE_USERNAME
  pass: $DATABASE_PASSWORD
  db: $DATABASE_NAME
EOF

ADMIN_EMAIL=$FORM_EMAIL timeout 60s node --no-experimental-webstorage backend ||true

# Default password for first login: 12345678
