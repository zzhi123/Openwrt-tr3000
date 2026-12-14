#!/usr/bin/env bash
# Run from the ImmortalWrt build root before publishing anything.
set -euo pipefail
config="$(dirname "$0")/.config"
target=$1
profile=cudy_tr3000-v1-112m
board=cudy,tr3000-v1-112m
images=("$target"/*-"$profile"-squashfs-sysupgrade.bin)
manifests=("$target"/*-"$profile".manifest)
[[ ${#images[@]} == 1 && -s ${images[0]} && ${#manifests[@]} == 1 && -s ${manifests[0]} ]]
image=${images[0]}
manifest=${manifests[0]}

# Check all explicitly selected packages plus the device and OpenClash dependencies.
packages=$(sed -n 's/^CONFIG_PACKAGE_\(.*\)=y$/\1/p' "$config")
for package in $packages kmod-usb3 kmod-mt7915e kmod-mt7981-firmware mt7981-wo-firmware \
    automount dnsmasq-full bash curl ca-bundle ip-full ruby ruby-yaml kmod-tun unzip \
    firewall4 kmod-nft-tproxy luci-compat kmod-inet-diag opkg; do
    awk -v p="$package" '$1 == p {found=1} END {exit !found}' "$manifest" || {
        echo "Missing required package: $package" >&2
        exit 1
    }
done
if grep -E '^(mihomo|v2ray-geoip|3proxy|luci-app-passwall2?|luci-app-ssr-plus) ' "$manifest"; then
    echo "Unexpected proxy package" >&2
    exit 1
fi
grep -E '^kernel - 6\.6\.159([~-]|$)' "$manifest"
grep -E '^luci-app-openclash - 0\.48\.002(-r[0-9]+)?$' "$manifest"

# Check the archive, appended metadata, and the actual device tree inside the kernel.
work=$(mktemp -d)
tar -tf "$image"
for member in CONTROL kernel root; do
    tar -xOf "$image" "sysupgrade-$profile/$member" > "$work/$member"
    test -s "$work/$member"
done
grep -Fx "BOARD=$profile" "$work/CONTROL"
test "$(head -c4 "$work/root")" = hsqs
staging_dir/host/bin/fwtool -i "$work/metadata.json" "$image"
jq -e --arg board "$board" --arg profile "$profile" '
    .supported_devices == [$board] and .version.board == $profile and
    .version.version == "24.10.7" and .version.revision == "r34055-54f94ca5b1e3"
' "$work/metadata.json"
fdtget -t bu "$work/kernel" /images/fdt-1 data | perl -ane 'print pack("C*",@F)' > "$work/board.dtb"
test "$(fdtget -t s "$work/board.dtb" / compatible)" = "$board mediatek,mt7981"
ubi=/soc/spi@1100a000/flash@0/partitions/partition@5c0000
test "$(fdtget -t s "$work/board.dtb" "$ubi" label)" = ubi
test "$(fdtget -t x "$work/board.dtb" "$ubi" reg)" = '5c0000 7000000'
unsquashfs -cat "$work/root" bin/config_generate | grep -F 'lan) ipad=${ipaddr:-"192.168.6.1"}'
unsquashfs -cat "$work/root" lib/upgrade/platform.sh | grep -F -A4 "$board)" | grep -F 'nand_do_upgrade "$1"'
echo "Verified $profile, 112 MiB UBI and required packages."
