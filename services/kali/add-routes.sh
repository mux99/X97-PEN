#!/bin/sh
NET=$(ip -4 -o addr show eth0 | awk '{print $4}' | cut -d. -f1-3)
for n in 10 20 30 40 50; do
  [ "$NET" = "10.60.$n" ] || ip route replace 10.60.$n.0/24 via $NET.254
done
exec "$@"