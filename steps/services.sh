#!/usr/bin/env bash
# Enables network, container and hardware-specific user services.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source-path=SCRIPTDIR source=../lib.sh
. "$repo/lib.sh"

info "System services"

# Containers and chroots may have systemctl without a running systemd.
if [ "$(ps -p 1 -o comm=)" != systemd ]; then
    printf 'PID 1 is not systemd, skipping services\n'
    exit 0
fi

for service in NetworkManager.service docker.service; do
    if systemctl is-enabled --quiet "$service"; then
        printf '%s already enabled\n' "$service"
    else
        run sudo systemctl enable --now "$service"
    fi
done

if [[ $(detect_profile) == laptop &&
      $(cat /sys/class/dmi/id/sys_vendor 2>/dev/null) == Framework &&
      $(cat /sys/class/dmi/id/product_name 2>/dev/null) == 'Laptop 13 (AMD Ryzen AI 300 Series)' ]]; then
    info "Framework microphone switching"
    run install -Db -m755 "$repo/system/framework-mic" "$HOME/.local/libexec/framework-mic"
    run install -Db -m644 "$repo/system/framework-mic.service" "$HOME/.config/systemd/user/framework-mic.service"
    run systemctl --user daemon-reload
    run systemctl --user enable framework-mic.service
    run systemctl --user restart framework-mic.service
fi
