#!/bin/sh
set -e

echo "[router] ip_forward=$(cat /proc/sys/net/ipv4/ip_forward)"
/firewall.sh
echo "[router] firewall loaded"
exec sleep infinity
