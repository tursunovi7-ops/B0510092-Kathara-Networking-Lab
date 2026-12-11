#!/bin/bash
# Obtain a lease only after 802.1X authorization, and retry after timeouts.
set -u
was_authorized=0
while true; do
    if wpa_cli -p /run/wpa_supplicant -i eth0 status 2>/dev/null | grep -qi '^suppPortStatus=Authorized$'; then
        if [ "$was_authorized" -eq 0 ]; then
            sleep 2
            was_authorized=1
        fi
        if ! ip -4 addr show dev eth0 | grep -q 'inet '; then
            timeout 25 dhclient -1 -v eth0 || true
        fi
    else
        if [ "$was_authorized" -eq 1 ]; then
            dhclient -r eth0 2>/dev/null || true
            ip -4 addr flush dev eth0
            was_authorized=0
        fi
    fi
    sleep 2
done
