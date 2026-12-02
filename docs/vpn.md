# VPN clients

VPNs run as NetworkManager connections, so nm-applet and the DMS VPN widget
list and toggle them. The repo only installs the plugins; the connections
(gateway, user, certificates) are created on each machine and stay out of the
repo.

| Feature | Plugin | Hosts |
|---|---|---|
| `openvpn` | NetworkManager-openvpn | LTNX-LeiAle1, TR |
| `fortisslvpn` | NetworkManager-openconnect (Fortinet SSL-VPN), openfortivpn CLI | LTNX-LeiAle1 (`profile-strobl`) |

WireGuard is built into NetworkManager and needs no plugin.

## Fortinet SSL-VPN (FortiClient)

The `fortisslvpn` feature uses openconnect's `fortinet` protocol, not
NetworkManager-fortisslvpn: that plugin is archived upstream and marked
insecure in nixpkgs (CVE-2026-91839, local root as soon as it's installed).

Create the connection once per machine, in nm-applet (VPN → Multi-protocol
VPN client (openconnect), protocol "Fortinet SSL VPN") or with nmcli:

```sh
sudo nmcli connection add type vpn vpn-type openconnect con-name <name> \
  vpn.data 'protocol=fortinet,gateway=<host>[:<port>],cookie-flags=1,gateway-flags=1,gwcert-flags=1,resolve-flags=1,lasthost-flags=1,autoconnect-flags=1,certsigs-flags=1,xmlconfig-flags=1'
```

The `*-flags=1` mark the secrets as agent-owned, and they are required. The
auth dialog logs in itself and hands NetworkManager the session cookie,
gateway and certificate as secrets. For a system-wide connection,
NetworkManager accepts system-owned secrets from an agent only if the user
may modify system connections (polkit `settings.modify.system`, admin auth).
The dialog also returns keys that can't be flagged (`form:*`,
`certificate:*`), so NetworkManager then keeps only the agent-owned secrets
and drops the rest, `*-flags=2` (not saved) included. Without flag 1 the
connection fails with "final secrets request failed to provide sufficient
secrets" (nmcli: "No valid secrets").

A private connection (`connection.permissions user:<user>`) avoids the admin
check, but NetworkManager 1.58 only starts private VPN connections if the
plugin declares `supports-safe-private-file-access` (CVE-2025-9615).
NetworkManager-openconnect 1.2.10 doesn't, so they fail with "The
'openconnect' plugin doesn't support private connections". A connection that
already stored secrets in `[vpn-secrets]` of
`/etc/NetworkManager/system-connections/<name>.nmconnection` needs that
section deleted (`sudo nmcli connection reload` after), since stored system
secrets trigger the admin check too.

Over SSH, NetworkManager refuses with "Not authorized to control networking"
(network control needs admin auth for inactive or remote sessions); use the
openconnect CLI below there.

Connect from nm-applet or the DMS widget: the openconnect auth dialog asks for
user, password and OTP, and asks once to accept the gateway's certificate if
it isn't publicly trusted. nm-applet loads the VPN plugins when it starts:
after the rebuild that adds a plugin, restart it (or log in again).

Without NetworkManager (debugging, or if the dialog fails):
`sudo openconnect --protocol=fortinet <host>:<port>`; it prints the
certificate pin to pass as `--servercert pin-sha256:...`. A wrong password
shows no error, the server only asks for it again.

Logins through a browser (SAML/SSO) that the dialog can't handle go through
the CLI instead, outside NetworkManager:
`sudo openfortivpn <host>:<port> --saml-login`, then open the printed URL.

## DNS and routes

DNS goes through systemd-resolved per link, so a VPN's pushed DNS works next
to NetBird; internal domains the VPN doesn't push go on the connection as
routing domains (`~<domain>`), see `docs/netbird.md` (DNS). Don't run a work
VPN while NetBird's `work` network is up, both install the same routes
(`docs/netbird.md`, Routing peer for the work network).
