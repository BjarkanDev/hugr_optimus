#!/bin/bash
# Installs the Husarnet start-up fixes. Run once on foc and once on primus:
#   sudo ./install.sh

set -e
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo: sudo $0"; exit 1; }
cd "$(dirname "$0")"

install -m 755 husarnet-wait-ready husarnet-watchdog /usr/local/bin/
install -d /etc/systemd/system/husarnet.service.d
install -m 644 husarnet-wait-ready.conf /etc/systemd/system/husarnet.service.d/
install -m 644 husarnet-watchdog.service husarnet-watchdog.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now husarnet-watchdog.timer
echo "Installed: husarnet waits for network and clock, watchdog checks every minute."

# Both Jetsons use 192.168.55.1 for USB networking, which confuses Husarnet.
# Keep it on primus (emergency access over USB cable), turn it off on foc.
if [ "$(hostname)" = "foc" ]; then
    systemctl disable --now nv-l4t-usb-device-mode >/dev/null 2>&1 || true
    ip link delete l4tbr0 >/dev/null 2>&1 || true
    echo "USB networking (192.168.55.1) disabled on foc."
fi
echo "Done. If you are connected over Husarnet, the session may pause for a few seconds."
