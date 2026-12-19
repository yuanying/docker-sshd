# docker-sshd

## Upgrading from 0.4.5 or earlier

The image no longer ships SSH host keys. Without a usable host key, the
**default `sshd` command will exit**. The entrypoint does not generate one.

Before upgrading, provision a unique host key for each server outside the
image and mount it read-only at its standard OpenSSH path. Keep it across
container replacements. If you already supply your own host key, verify that
`sshd` can read it. Do not reuse keys from older images.

If the host key changes, verify the new fingerprint through a trusted channel
before updating clients' `known_hosts`. `GITHUB_USER` controls user login,
not server identity.
