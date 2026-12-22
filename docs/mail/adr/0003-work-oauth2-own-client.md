# Work logs in with OAuth2, through our own Internal client

Work is a Google Workspace account, where app passwords may be turned
off by the admin, so Work logs into Gmail (IMAP and SMTP) with OAuth2,
while Personal and FreeBSD keep app passwords, which need no token
handling. The OAuth2 client is our own: a Desktop app client in a GCP
project of the Workspace's organization, whose consent screen is
Internal. An Internal app needs no verification by Google, its refresh
tokens do not expire after 7 days like those of an unpublished
External app, and the Workspace treats it as one of its own. Its id
and secret stay out of this repo, as a mail-secret.

## Considered Options

- **Client**: Thunderbird's public client, used at first because
  Workspaces commonly let Thunderbird in. Dropped: it means posing as
  Thunderbird, which Google's terms do not allow, and breaks whenever
  Mozilla rotates it. A client in a personal GCP project (External,
  published unverified) was not needed: it works only while the
  Workspace admin does not block unconfigured third-party apps.
- **mbsync XOAUTH2**: Homebrew's isync uses the system libsasl2, whose
  own OAUTHBEARER plugin needs an Apple-specific callback mbsync does
  not provide. The cyrus-sasl-xoauth2 plugin, built from a pinned commit
  into `~/.local/lib/sasl2` and found through `SASL_PATH`, works with
  that isync. Rejected: the benswift/homebrew-tap isync, a rebuild of
  isync and cyrus-sasl from a two-commit tap whose build was broken by
  openssl@4; and email-oauth2-proxy, one more daemon between mbsync and
  Gmail.
- **Tokens**: `mail-oauth2`, a stdlib-only script, rather than neomutt's
  `mutt_oauth2.py`, which keeps its tokens in a GPG-encrypted file (the
  user's key is expired); the refresh token goes to the Keychain through
  mail-secret, like every other secret.
