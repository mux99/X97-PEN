# --- INTENTIONALLY OLD BASE IMAGE ---
# Debian Jessie shipped Samba 4.2.x, which is affected by CVE-2017-7494
# ("SambaCry" / is-known-pipename RCE). Jessie is EOL, so we pull from
# the Debian archive mirror instead of the normal (removed) repos.
# This box represents "the old ERP file server nobody ever decommissioned."

FROM debian:8.6

RUN echo "deb http://snapshot.debian.org/archive/debian/20170515T000000Z/ jessie main" > /etc/apt/sources.list
RUN apt-get -o Acquire::Check-Valid-Until=false update && \
    apt-get install -y --force-yes --no-install-recommends -o Acquire::Retries=5 samba
RUN rm -rf /var/lib/apt/lists/*

COPY smb.conf /etc/samba/smb.conf
COPY readme.txt /srv/erp/import/readme.txt
RUN chmod -R 0777 /srv/erp/import

EXPOSE 139 445

CMD ["smbd", "-F", "--no-process-group"]
