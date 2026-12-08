# STUB - remote-access VPN gateway (DMZ). A real OpenVPN container is
# a reasonable later upgrade if you want a VPN-specific session; for
# now it just opens 1194/udp so it's visible during recon.

FROM debian:12-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends socat && \
    rm -rf /var/lib/apt/lists/*

COPY ssh/sshd-mgmt.conf /tmp/sshd-mgmt.conf
COPY ssh/banner.txt /etc/ssh/banner.txt

RUN apk add --no-cache openssh sudo && \
    ssh-keygen -A && \
    adduser -D -s /bin/sh itadmin && \
    echo 'itadmin:Norvantec1979!' | chpasswd && \
    echo 'root:Norvantec1979!' | chpasswd && \
    addgroup itadmin wheel && \
    echo '%wheel ALL=(ALL) ALL' > /etc/sudoers.d/wheel && \
    cat /tmp/sshd-mgmt.conf >> /etc/ssh/sshd_config && \
    rm /tmp/sshd-mgmt.conf && \
    printf '#!/bin/sh\n/usr/sbin/sshd\n' > /docker-entrypoint.d/05-sshd.sh && \
    chmod +x /docker-entrypoint.d/05-sshd.sh

EXPOSE 1194/udp 22

CMD ["socat", "UDP-LISTEN:1194,fork,reuseaddr", "SYSTEM:echo stub-vpn-gw"]
