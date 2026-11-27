#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 4 || $# -gt 5 ]]; then
  echo "usage: $0 VERSION ARCH BINARY OUTPUT_DIR" >&2
  exit 2
fi

package_name=${5:-hokio-agent}
case "$package_name" in hokio|hokio-agent) ;; *) exit 2 ;; esac
version=$1
architecture=$2
binary=$(realpath "$3")
output_dir=$(realpath -m "$4")

[[ "$version" =~ ^[0-9][0-9A-Za-z.+:~_-]*$ ]] || { echo "invalid package version" >&2; exit 2; }
[[ "$architecture" == "amd64" || "$architecture" == "arm64" ]] || { echo "unsupported architecture" >&2; exit 2; }
[[ -f "$binary" ]] || { echo "release binary not found: $binary" >&2; exit 2; }

build_root=$(mktemp -d)
trap 'rm -rf -- "$build_root"' EXIT
chmod 0755 "$build_root"

install -d -m 0755 \
  "$build_root/DEBIAN" \
  "$build_root/usr/bin" \
  "$build_root/usr/share/doc/$package_name"
install -m 0755 "$binary" "$build_root/usr/bin/$package_name"

cat >"$build_root/DEBIAN/control" <<EOF
Package: $package_name
Version: $version
Section: net
Priority: optional
Architecture: $architecture
Maintainer: Takhayal <packages@hokio.top>
Depends: libc6 (>= 2.17), zlib1g, ca-certificates
Homepage: https://hokio.dev
Description: Secure outbound connector for Hokio
 Hokio Agent gives a local application a permanent HTTPS URL without opening
 an inbound firewall port. Registration uses a short-lived one-time code and
 the connector runs as the current user.
EOF

cat >"$build_root/usr/share/doc/$package_name/copyright" <<'EOF'
Copyright: 2026 Takhayal
License: Proprietary
EOF

cat >"$build_root/usr/share/doc/$package_name/README.Debian" <<'EOF'
Hokio Agent does not start a privileged system service during installation.
Register and enable the per-user service explicitly:

  hokio-agent login --port 5000
  hokio-agent service install --start
EOF

if [[ "$package_name" == hokio ]]; then
  sed -i 's/^Depends:.*/Depends: ca-certificates/' "$build_root/DEBIAN/control"
  printf '%s\n' 'Run hokio setup to connect your local app. Run hokio run or configure a user service explicitly.' >"$build_root/usr/share/doc/hokio/README.Debian"
fi

install -d -m 0755 "$output_dir"
package="$output_dir/${package_name}_${version}_${architecture}.deb"
dpkg-deb --root-owner-group --build "$build_root" "$package"
sha256sum "$package" >"$package.sha256"
echo "$package"

