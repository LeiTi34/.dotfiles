# VPN clients

VPNs run as NetworkManager connections, so nm-applet and the DMS VPN widget
list and toggle them. The repo only installs the plugins; the connections
(gateway, user, certificates) are created on each machine and stay out of the
repo.

| Feature | Plugin | Hosts |
|---|---|---|
| `openvpn` | NetworkManager-openvpn | LTNX-LeiAle1, TR |
| `fortisslvpn` | NetworkManager-openconnect (Fortinet SSL-VPN), openfortivpn CLI | LTNX-LeiAle1 (`profile-strobl`) |
| `ipsec` | NetworkManager-libreswan (IPsec, e.g. FortiGate dial-up), libreswan's pluto | LTNX-LeiAle1 (`profile-polo`) |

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

## IPsec (FortiClient "IPsec VPN")

FortiClient profiles of type "IPsec VPN" (IKE, pre-shared key, XAuth) are not
SSL-VPN: openconnect gets a 404 on `/remote/login`. The `ipsec` feature runs
them through NetworkManager-libreswan:

- `services.libreswan` runs pluto (`ipsec.service`) from boot. The plugin
  only reuses a running pluto; it can't start one itself, because nixpkgs
  points it to `libexec/{_stackmanager,pluto}`, which libreswan 5.4 doesn't
  have.
- `ikev1-policy=accept`: libreswan 5 drops IKEv1 by default, FortiGate
  dial-up uses it. The plugin only sends `conn` sections, so the policy goes
  into the global `config setup`.
- The plugin declares `supports-safe-private-file-access`, so the connection
  can belong to the user and is created without sudo.

A FortiGate profile with IKEv1, aggressive mode, Mode Config, PSK + XAuth,
phase 1 AES256/SHA256 DH 5 and phase 2 AES256/SHA256 or AES128/SHA1 with
PFS DH 5:

```sh
nmcli connection add type vpn vpn-type libreswan con-name <name> \
  connection.permissions "user:$USER" connection.autoconnect no \
  vpn.data 'right=<gateway>, ikev2=never, leftid=%any, leftusername=<user>, ike=aes256-sha2_256;modp1536, esp=aes256-sha2_256;modp1536\,aes128-sha1;modp1536, ikelifetime=86400s, salifetime=43200s, dpddelay=20s, dpdtimeout=120s, pskinputmodes=save, pskvalue-flags=0, xauthpasswordinputmodes=save, xauthpassword-flags=0'
nmcli --ask connection up <name>   # asks for PSK and XAuth password, saves them
```

- Aggressive mode is only on when `leftid` is set; `%any` sends the local IP
  as ID, close to FortiClient's empty Local ID.
- `ike=` needs exactly one DH group in aggressive mode. In `esp=`, either all
  proposals name a group (PFS) or none; inside `vpn.data` the comma between
  them is escaped (`\,`).
- Without `rightsubnet`/`rightsubnets` the connection tunnels everything:
  libreswan ignores the FortiGate's split-include networks unless
  `cisco-split=yes`, which the plugin can't set. For a split tunnel list the
  networks: `rightsubnets=<net>/<len>\,<net>/<len>`.

Logs: `journalctl -u NetworkManager` (plugin) and `journalctl -u ipsec`
(pluto); state with `sudo ipsec status` and `sudo ipsec trafficstatus`.
`global ikev1-policy=drop` means the policy is missing, `_stackmanager` in
an error means `ipsec.service` isn't running, `NO_PROPOSAL_CHOSEN` means the
algorithms or DH group don't match, `received Hash Payload does not match
computed value` means a wrong PSK. "Invalid character in password." (in the
NetworkManager log) means the PSK contains `"` or a newline; a pasted secret
often ends in one, and `nmcli --ask` stores it as is.

## DNS and routes

DNS goes through systemd-resolved per link, so a VPN's pushed DNS works next
to NetBird; internal domains the VPN doesn't push go on the connection as
routing domains (`~<domain>`), see `docs/netbird.md` (DNS). Don't run a work
VPN while NetBird's `work` network is up, both install the same routes
(`docs/netbird.md`, Routing peer for the work network).
