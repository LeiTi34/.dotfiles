# VPN clients

VPNs run as NetworkManager connections, so nm-applet and the DMS VPN widget
list and toggle them. The repo only installs the plugins; the connections
(gateway, user, certificates) are created on each machine and stay out of the
repo.

| Feature | Plugin | Hosts |
|---|---|---|
| `openvpn` | NetworkManager-openvpn | LTNX-LeiAle1, TR |
| `fortisslvpn` | NetworkManager-openconnect (Fortinet SSL-VPN), openfortivpn CLI | LTNX-LeiAle1 |

WireGuard is built into NetworkManager and needs no plugin.

## Fortinet SSL-VPN (FortiClient)

The `fortisslvpn` feature uses openconnect's `fortinet` protocol, not
NetworkManager-fortisslvpn: that plugin is archived upstream and marked
insecure in nixpkgs (CVE-2026-91839, local root as soon as it's installed).

Create the connection once per machine, in nm-applet (VPN → Multi-protocol
VPN client (openconnect), protocol "Fortinet SSL VPN") or with nmcli:

```sh
nmcli connection add type vpn vpn-type openconnect con-name <name> \
  vpn.data 'protocol=fortinet,gateway=<host>[:<port>]'
```

Connect from nm-applet or the DMS widget: the openconnect auth dialog asks for
user, password and OTP, and asks once to accept the gateway's certificate if
it isn't publicly trusted.

Logins through a browser (SAML/SSO) that the dialog can't handle go through
the CLI instead, outside NetworkManager:
`sudo openfortivpn <host>:<port> --saml-login`, then open the printed URL.

## DNS and routes

DNS goes through systemd-resolved per link, so a VPN's pushed DNS works next
to NetBird; internal domains the VPN doesn't push go on the connection as
routing domains (`~<domain>`), see `docs/netbird.md` (DNS). Don't run a work
VPN while NetBird's `work` network is up, both install the same routes
(`docs/netbird.md`, Routing peer for the work network).
