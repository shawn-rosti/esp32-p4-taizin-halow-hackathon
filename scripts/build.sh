#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
upstream="$repo_root/vendor/T-Halow-P4"
defaults="$upstream/examples/halow_netif/sdkconfig.defaults"
revision_config='CONFIG_ESP32P4_SELECTS_REV_LESS_V3=y'

git -C "$repo_root" submodule update --init vendor/T-Halow-P4

if ! grep -Fqx "$revision_config" "$defaults"; then
    git -C "$upstream" apply "$repo_root/patches/esp32p4-rev-v1.0.patch"
fi

cd "$upstream/examples/halow_netif"
idf.py set-target esp32p4
idf.py build
