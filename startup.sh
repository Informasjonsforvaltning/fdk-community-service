#!/bin/bash

echo "Community Docker container has been started"

setup-msmtp.sh

# Setup a cron schedule (every hour)
# Staging does not send email, so the retention job discards it
echo "*/15 * * * * TEST_MODE=$TEST_MODE TEST_EMAIL=$TEST_EMAIL SENDMAIL=/bin/true API_TOKEN=$API_TOKEN API_TOKEN_WRITE=$API_TOKEN_WRITE TOKEN_UID=$TOKEN_UID BASE_URL='https://community.staging.fellesdatakatalog.digdir.no' flock -n /tmp/user-retention.lock /usr/local/bin/user-retention.sh >> /usr/src/app/files/log/cron.log 2>&1
# This extra line makes it a valid cron" > scheduler.txt

crontab scheduler.txt
cron -f &

NODEBB_CONFIG="/opt/config/config.json"
node ./nodebb activate nodebb-plugin-fdk-resource-link --config="$NODEBB_CONFIG"
node ./nodebb activate nodebb-plugin-fdk-consent --config="$NODEBB_CONFIG"
node ./nodebb activate nodebb-plugin-dbsearch --config="$NODEBB_CONFIG"
node ./nodebb activate nodebb-plugin-sso-oauth2-multiple --config="$NODEBB_CONFIG"

export FORCE_BUILD_BEFORE_START=true
echo "Running entrypoint.sh"
entrypoint.sh
