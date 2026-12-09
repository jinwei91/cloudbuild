#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Update System Name
find . -type f -exec sed -i 's/ImmortalWRT/ImmortalWrt/g' {} +

# Update Default IP
sed -i 's/192\.168\.[0-9]*\.[0-9]*/192.168.50.1/g' package/base-files/files/bin/config_generate
find ./feeds/luci/modules/luci-mod-system/ -type f -name 'flash.js' -exec sed -i 's/192\.168\.[0-9]*\.[0-9]*/192.168.50.1/g' {} +

# Update Hostname
sed -i "s/hostname='.*'/hostname='OpenWrt'/g" package/base-files/files/bin/config_generate
find ./feeds/luci/modules/luci-mod-status/ -type f -name "10_system.js" -exec sed -i "s/(\(luciversion || ''\))/(\1) + (' \/ Built on $OPENWRT_BUILD_DATE')/g" {} +

# Update Default Theme
find ./feeds/luci/collections/ -type f -name "Makefile" -exec sed -i "s/luci-theme-bootstrap/luci-theme-argon/g" {} +

# Update Qualcomm DTS Files
DTS_PATH="./target/linux/qualcommax/dts/"
find $DTS_PATH -type f ! -iname '*nowifi*' -exec sed -i 's/ipq\(6018\|8074\).dtsi/ipq\1-nowifi.dtsi/g' {} +

# sing-box: pin PKG_VERSION to upstream v1.14.8 (bumped 12-09 from v1.14.7, owner approved;
# v1.14.8 adds TLS-HRR fragmentation fix + UDP/tproxy batching improvements;
# feeds/packages still pins 1.14.3,
# which lacks the X25519MLKEM768 REALITY fix; v1.14.5+ includes it — #4520)
SB_DIR="$(find feeds -maxdepth 5 -type d -path '*/net/sing-box' | head -n1)"
if [ -n "$SB_DIR" ] && [ -f "$SB_DIR/Makefile" ]; then
  sed -i \
    -e "s|^PKG_VERSION:=.*|PKG_VERSION:=1.14.8|" \
    -e "s|^PKG_RELEASE:=.*|PKG_RELEASE:=1|" \
    -e "s|^PKG_HASH:=.*|PKG_HASH:=253d963ad2a3faca734a0fdb83eaa4fcb56b904617f2da40a52a1b05123a03b2|" \
    "$SB_DIR/Makefile"
  grep -q "^PKG_VERSION:=1.14.8" "$SB_DIR/Makefile" || { echo "::error::sing-box version pin failed"; exit 1; }
  echo "sing-box pinned to upstream v1.14.8 (MLKEM fix + TLS-HRR/UDP improvements)"
else
  echo "::error::feeds/packages/net/sing-box not found"
  exit 1
fi
