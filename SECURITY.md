# Security policy

Please report vulnerabilities privately through
[GitHub security advisories](../../security/advisories/new) rather than public issues.
Include the platform, YFMP version and steps to reproduce. You should get a reply within a week.

Scope notes:

- YFMP has no server. Sync talks only to the Supabase project **you** connect; its keys are kept
  in the platform secure store (Keychain, Keystore, libsecret, Windows Credential Manager).
- The local stream proxy listens only on `127.0.0.1`.
- Release builds are currently unsigned on iOS, macOS and Windows; check downloads against
  `SHA256SUMS.txt` in the release.
