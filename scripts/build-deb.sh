#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "usage: $0 VERSION ARCH BINARY OUTPUT_DIR" >&2
  exit 2
fi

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
  "$build_root/usr/share/doc/hokio-agent"
install -m 0755 "$binary" "$build_root/usr/bin/hokio-agent"

cat >"$build_root/DEBIAN/control" <<EOF
Package: hokio-agent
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

cat >"$build_root/usr/share/doc/hokio-agent/copyright" <<'EOF'
Copyright: 2026 Takhayal
License: Proprietary
EOF

cat >"$build_root/usr/share/doc/hokio-agent/README.Debian" <<'EOF'
Hokio Agent does not start a privileged system service during installation.
Register and enable the per-user service explicitly:

  hokio-agent login --port 5000
  hokio-agent service install --start
EOF

install -d -m 0755 "$output_dir"
package="$output_dir/hokio-agent_${version}_${architecture}.deb"
dpkg-deb --root-owner-group --build "$build_root" "$package"
sha256sum "$package" >"$package.sha256"
echo "$package"

