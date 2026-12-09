# SSH between the hosts

Every host runs sshd (feature `openssh`). Logging in to a host uses that
host's own key: an SSH key item in the personal Bitwarden vault, named after
the host (`LTNX-LeiAle1`, `PCNX-LeiAle1`). rbw's agent serves the private
halves (feature `bitwarden`); the public halves are in
`modules/features/openssh.nix`, which uses them twice:

- server: the host trusts its own key
  (`users.users.alex.openssh.authorizedKeys.keys`). `~/.ssh/authorized_keys`
  is read as well, so keys added there by hand keep working.
- client: a `Host` block per host (also matching the lowercase name and the
  alias `ltnx`/`pcnx`) with `IdentitiesOnly yes` and the public key as
  `IdentityFile`, so ssh offers only that key from the agent.

The vault has to be unlocked (`rbw unlock`) for the agent to sign.

## Add a host

1. In the web vault: New → SSH key, named after the host (Bitwarden
   generates ED25519).
2. `rbw sync`, then copy the public key from `ssh-add -L` (match the
   fingerprint against the vault item) into `hostKeys` in
   `modules/features/openssh.nix`, and add an alias to `aliases`.
3. Rebuild the new host and every host that should connect to it.
