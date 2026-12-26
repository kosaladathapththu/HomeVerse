# Optional HomeVerse sync server

This is an opt-in, single-process reference server. Nothing is deployed by this
repository update. Android/iOS play remains local when disconnected.

## Setup
1. On a private Linux server with Node.js 20+, generate a different random key
   for each person's shared save:
   `openssl rand -hex 32`
2. Store the key privately in an environment file readable only by the service
   account (mode 0600). Set HOMEVERSE_SYNC_KEYS to that key, or a comma-separated
   list of independent keys. Set HOMEVERSE_SYNC_DATA to an absolute private
   directory outside the web root. Do not commit keys or expose them in logs.
3. Run `node server.mjs` with those environment variables as an unprivileged
   user. Use a service manager and **one** process only. It binds to
   127.0.0.1:8787 by default (PORT can change).
4. Configure an HTTPS reverse proxy for your domain, forwarding /v1/save to
   http://127.0.0.1:8787. Enforce TLS, a 5 MiB request limit, timeouts and rate
   limiting; do not expose the upstream port. Keep Authorization headers out
   of logs. Verify the certificate and test with a disposable key first.
5. On phone A: Settings > Device synchronization, enter
   https://YOUR-DOMAIN/v1/save and the generated key. Read the consent text.
   Choose Upload this phone after reviewing the initial snapshot.
6. On phone B: use the same URL and key from its local profile. Review both
   versions and choose Use server version only if you want to replace local
   progress. Back up each phone first. Both phones then check approximately
   every 30 seconds while open.

## Safety and limitations
- The private key grants full read/write access to ONE shared save. It is not
  a HomeVerse login or password. Keep it secret and do not send it in chat.
- A new connection needs an explicit choice when versions differ. In-session
  auto synchronization uses an acknowledged base and revision-checked writes.
  Divergent edits are NOT merged. A changed preview requires a fresh decision.
- Keys and endpoints are kept in memory, so reconnect after an app restart.
  No background service, browser sync, push messages or photo upload.
- Data is protected in transit by the configured HTTPS proxy but is stored in
  plaintext on your server. This includes personal calendar/routine history.
  Restrict filesystem and backup access; encrypt the server disk if needed.
- Local account deletion/disconnect does not delete the server file. To remove
  a server copy, stop the service, remove its key from the allowlist and delete
  the matching SHA-256(key).json in the private data directory (and backups).
  Rotate a leaked key; never reuse it for another person's save.
- This reference service is not a public multi-tenant production account system.
  Do not expose it to the public without deployment/security review. Server
  operator is responsible for uptime, backups and access control.
- Device settings, existing local alerts and matching appliance photos stay
  local. A removed appliance may no longer show its old photo.
- Test conflicts, connectivity loss, reconnects and OS-specific behavior before
  relying on synchronization for important data.

## Local integration test
From this directory, run `node --test server.test.mjs`. It starts an isolated
loopback test service with temporary keys and storage and removes them afterwards.
