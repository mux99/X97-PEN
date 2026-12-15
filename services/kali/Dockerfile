# Student attack box - starts on the DMZ network only (external
# attacker foothold). Base Kali image; add tools as the course needs
# them session by session rather than installing everything up front.

FROM kalilinux/kali-rolling

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        nmap dnsutils whois iputils-ping curl \
        smbclient enum4linux-ng hydra john \
        openssh-client netcat-traditional \
        subfinder nano man recon-ng net-tools iproute2 \
        ftp exploitdb \
    && rm -rf /var/lib/apt/lists/*

COPY scripts/ /root/demo/

COPY add-routes.sh /usr/local/bin/add-routes.sh
RUN chmod +x /usr/local/bin/add-routes.sh
ENTRYPOINT ["/usr/local/bin/add-routes.sh"]

WORKDIR /root
CMD ["sleep", "infinity"]
