#!/bin/bash

# Declare site in YAML, as documented here: https://help.alwaysdata.com/en/docs/development/marketplace/build-application-script/
# site:
#     type: php
#     path: '{INSTALL_PATH_RELATIVE}'
#     php_version: '8.5'
#     ssl_force: true
# database:
#     type: mysql
# requirements:
#     disk: 100
# form:
#     email:
#         type: email
#         label:
#             en: Email
#             fr: Email
#         max_length: 255
#     admin_username:
#         label:
#             en: Administrator username
#             fr: Nom d'utilisateur de l'administrateur
#         max_length: 255
#     admin_password:
#         type: password
#         label:
#             en: Administrator password
#             fr: Mot de passe de l'administrateur
#         max_length: 255

set -e

export MATOMO_VERSION=5.14.3
export EXTRATOOLS_VERSION=5.4.5

# https://matomo.org/faq/on-premise/matomo-requirements/
# Download
wget -O- --no-hsts https://builds.matomo.org/matomo-$MATOMO_VERSION.zip | bsdtar --strip-components=1 -xf -

# https://plugins.matomo.org/ExtraTools#documentation
cd plugins
wget -O- --no-hsts https://github.com/Digitalist-Open-Cloud/Matomo-Plugin-ExtraTools/archive/refs/tags/$EXTRATOOLS_VERSION.zip | bsdtar --strip-components=0 -xf -
mv Matomo-Plugin-ExtraTools-$EXTRATOOLS_VERSION ExtraTools
cd

php console plugin:activate ExtraTools --quiet || true
php console config:set 'ExtraTools.db_backup_path="path/tmp"'

# Install
php console matomo:install --db-username="$DATABASE_USERNAME" --db-pass="$DATABASE_PASSWORD" --db-host="$DATABASE_HOST" --db-name="$DATABASE_NAME" --first-user="$FORM_ADMIN_USERNAME" --first-user-email="$FORM_EMAIL" --first-user-pass="$FORM_ADMIN_PASSWORD" --do-not-drop-db --force || true

php console site:add --name=mysite --urls="https://$USER.$RESELLER_DOMAIN" ||true

## ExtraTools is not compatible with Matomo 6: https://plugins.matomo.org/ExtraTools#description / https://github.com/Digitalist-Open-Cloud/Matomo-Plugin-ExtraTools/issues/80
