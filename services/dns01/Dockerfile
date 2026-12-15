# dns01 - Norvantec internal DNS (BIND 9), sitting in the DMZ.
#
# Planted findings:
#   - zone transfers (AXFR) allowed to anyone -> leaks every hostname,
#     including the internal ones that should never be visible from the DMZ
#   - one zone for everything: internal hosts are published in the same
#     zone as the public ones (no split-horizon)
#   - BIND version answered to CHAOS "version.bind" queries (default)

FROM debian:12-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends bind9 openssh-server && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -m -s /bin/bash dnsadmin && \
    echo 'dnsadmin:Charleroi1979!' | chpasswd

COPY named.conf.options /etc/bind/named.conf.options
COPY named.conf.local   /etc/bind/named.conf.local
COPY db.norvantec.lab   /etc/bind/db.norvantec.lab
COPY db.10.60.10        /etc/bind/db.10.60.10

COPY ssh/sshd-dns.conf  /etc/ssh/sshd_config.d/mgmt.conf
COPY ssh/banner.txt     /etc/ssh/banner.txt
COPY entrypoint.sh      /entrypoint.sh
RUN chmod +x /entrypoint.sh && mkdir -p /run/sshd && sshd -t

# Fail the build early if a zone or the config has a typo
RUN named-checkconf && \
    named-checkzone norvantec.lab /etc/bind/db.norvantec.lab && \
    named-checkzone 10.60.10.in-addr.arpa /etc/bind/db.10.60.10

EXPOSE 53/tcp 53/udp 443/tcp

ENTRYPOINT ["/entrypoint.sh"]
