FROM ghcr.io/nodebb/nodebb:4.13.2

USER root

RUN apt-get update && \
    apt-get -y upgrade && \
    apt-get -y install cron jq msmtp curl logrotate && \
    apt-get -y remove exim4-base exim4-config exim4-daemon-light && \
    ln -s /usr/bin/msmtp /usr/sbin/sendmail

RUN npm install -g npm@12 && npm cache clean --force

# PLUGINS
COPY ./nodebb-plugin-sso-oauth2-multiple ./nodebb-plugin-sso-oauth2-multiple
COPY ./nodebb-plugin-fdk-resource-link ./nodebb-plugin-fdk-resource-link
COPY ./nodebb-plugin-fdk-consent ./nodebb-plugin-fdk-consent

# PATCHES
COPY ./patches/nodebb/ ./
COPY ./patches/nodebb-plugin-ntfy/ ./node_modules/nodebb-plugin-ntfy/
COPY ./patches/nodebb-theme-harmony/ ./node_modules/nodebb-theme-harmony/

# MAIL TEMPLATES FOR USER RETENTION
COPY mail-template-delete-6weeks.html /
COPY mail-template-delete-7days.html /
COPY mail-template-delete-1days.html /
COPY mail-template-deleted.html /

RUN chown 1000:1000 -R \
    ./nodebb-plugin-fdk-resource-link \
    ./nodebb-plugin-fdk-consent \
    ./nodebb-plugin-sso-oauth2-multiple

COPY nodebb/config.json /opt/config
COPY user-retention.sh /usr/local/bin
COPY startup.prod.sh /usr/local/bin/startup.sh
COPY setup-msmtp.sh /usr/local/bin
COPY logrotate-cron-log /etc/logrotate.d/cron-log
RUN chmod +x /usr/local/bin/user-retention.sh \
    /usr/local/bin/startup.sh \
    /usr/local/bin/setup-msmtp.sh

RUN npm install \
    ./nodebb-plugin-sso-oauth2-multiple \
    ./nodebb-plugin-fdk-resource-link \
    ./nodebb-plugin-fdk-consent

RUN npm audit fix; exit 0
    
RUN mkdir -p ./files/log

ENTRYPOINT ["tini", "--", "startup.sh"]
