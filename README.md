# Hokio APT Repository

Official signed Debian repository for Hokio Agent on Ubuntu and Debian.
The repository contains release packages and public signing metadata only; the
Hokio application source remains private.

## Install

```bash
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://m-nader90.github.io/hokio-apt/hokio-archive-keyring.gpg \
  | sudo tee /etc/apt/keyrings/hokio-archive-keyring.gpg >/dev/null
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/hokio-archive-keyring.gpg] https://m-nader90.github.io/hokio-apt stable main" \
  | sudo tee /etc/apt/sources.list.d/hokio.list >/dev/null
sudo apt update
sudo apt install hokio-agent
```

After installation, register the device and enable automatic startup for the
current user:

```bash
hokio-agent login --port 5000
hokio-agent service install --start
```

## Update or remove

```bash
sudo apt update && sudo apt upgrade hokio-agent
sudo apt purge hokio-agent
```

Removing the package intentionally leaves the current user's connector state
in `~/.config/hokio`. Run `hokio-agent logout --yes` before removal when the
local credential should also be revoked locally.

## Supported architectures

- `amd64`
- `arm64`

Packages are generated from the verified glibc release binaries published in
[`m-nader90/hokio-releases`](https://github.com/m-nader90/hokio-releases).

