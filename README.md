# Kathara Networking & Cybersecurity Lab

A multi-service Kathara lab demonstrating VLAN segmentation, OpenWrt inter-VLAN routing/firewalling, inline Suricata IPS, EveBox event viewing, FreeRADIUS-backed network access control, DNS, and an optional WireGuard configuration path.

> **Public-repository safety:** This repository is a sanitized copy. Private TLS keys and the local WireGuard client configuration were intentionally excluded. Replace every `CHANGE_ME_BEFORE_RUNNING` placeholder with unique lab-only credentials before running the relevant services. Never commit real passwords, shared secrets, private keys, VPN profiles, or production configuration.

## Repository contents

- `lab.conf` — Kathara topology, node images, interfaces, resource limits, and published ports.
- `*.startup` — startup scripts for the lab nodes.
- `shared/` — helper scripts, OpenWrt configuration, FreeRADIUS SQL module configuration, and public certificate material.
- `start-cnsa2.ps1` — Windows PowerShell launcher for a lab hosted in Ubuntu on WSL.
- `suricata/` and `dns/` — service configuration directories.

## Main components

- Open vSwitch connects the lab segments.
- OpenWrt provides routing, firewalling, and the optional WireGuard integration.
- Suricata runs inline between the switch and firewall paths; EveBox provides an event viewer.
- FreeRADIUS and the NAC-related startup scripts support 802.1X/RADIUS authentication.
- Technitium DNS provides the lab DNS service.
- Kali and the user/web-server nodes provide test endpoints.

The exact topology and node interface assignments are defined in `lab.conf`; consult it rather than assuming interface names or IP assignments.

## Requirements

- Linux with Docker Engine and Kathara, or Windows with WSL2, Ubuntu, Docker available inside WSL, and Kathara installed in that Ubuntu distribution.
- Access to the container images referenced in `lab.conf`.
- Sufficient memory/CPU for the configured nodes.

Some images are custom or third-party images. Their availability and behavior depend on their publishers; this repository does not build or distribute those images.

## Before first run

1. Review `lab.conf` and ensure the image names are available in your environment.
2. Set a new, random lab-only RADIUS shared secret in both:
   - `radius.startup` (`secret = ...`)
   - `shared/hostapd-nac.conf` (`auth_server_shared_secret=...`)
3. Set the database password in `shared/radius-sql/sql` (`password = ...`) to the password configured for your lab's RADIUS SQL database.
4. Keep local credentials and private files out of Git. The `.gitignore` excludes common private-key and local WireGuard files.
5. The files under `shared/cnsa2/` contain public certificate material only. `radius.startup` generates the CA/server private keys inside the lab when the required key is absent.
6. WireGuard is optional. The private `shared/wireguard-client.conf` is not included. If you use WireGuard, create that local file with your own valid peer configuration; do not commit it.

The SQL database/container setup is environment-specific. `start-cnsa2.ps1` expects an existing Docker container named `radius-db` in the Ubuntu WSL environment and uses the credentials in the SQL module configuration. Adjust that setup to match your own environment before using the launcher.

## Run the lab

From the directory containing `lab.conf`:

```bash
kathara lstart
```

To stop and remove the lab containers:

```bash
kathara lclean
```

On Windows, `start-cnsa2.ps1` is provided as an environment-specific launcher. Review the script and its prerequisites before running it from PowerShell. It expects an Ubuntu WSL distribution, Docker, Kathara, and the pre-existing `radius-db` container.

## Security notes

- Use disposable lab credentials only.
- Do not expose management ports to untrusted networks.
- Do not reuse production passwords or VPN keys.
- Treat logs and exported configurations as potentially sensitive.
- If a credential or private key was ever committed to a public repository, rotate it; deleting the file in a later commit does not remove it from Git history.

## Disclaimer

Educational lab configuration only. Review and adapt all scripts, images, addressing, and security settings for your own authorized environment. Startup scripts and configurations have not been validated against your local Docker/Kathara installation by this repository preparation process.
