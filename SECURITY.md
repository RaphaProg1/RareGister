
# Security Policy — RareGister

The security of the RareGister community and its data is taken seriously. If you discover a vulnerability, **please do not open a public issue**.

## Supported Versions

| Version | Security Support |
|---|---|
| `main` branch and latest published Release | Yes |
| Older versions / outdated debug APKs | No |

## Reporting a Vulnerability

1. **Preferred (private GitHub report):** use the **Security → Advisories → Report a vulnerability** tab in this repository.
2. **Alternative (email):** send an email to `raphael.palhares1006@gmail.com` with the subject `[SECURITY] RareGister - short summary`.

If possible, include:

- The screen, endpoint, Supabase table/RPC, or file involved;
- Steps to reproduce (using only your own test accounts);
- Expected impact and screenshots or logs without third-party personal data.

## Response Timeline

- **Initial acknowledgment:** within 72 hours.
- **Assessment and remediation plan:** within 7 calendar days, depending on severity.
- **Coordinated disclosure:** we ask that you wait until the vulnerability has been fixed before publishing technical details.

## Scope

- Supabase Row Level Security (RLS) vulnerabilities (unauthorized reading, editing, or deletion of other users' data);
- Unauthorized manipulation of XP, levels, counters, or notifications outside their designated triggers;
- Storage bucket rule bypasses involving `avatars`, `post-images`, and `stories` (uploads outside `USER_UUID/...`);
- Exposure of exact sighting locations (the app should store approximate locations only);
- Exposure of `service_role`, private Firebase keys, or OAuth secrets in the app or repository;
- Deep link vulnerabilities (`raregister://`) or vulnerabilities in pages hosted under `netlify-link-site`.

## Out of Scope

- Use of the public key (`SUPABASE_PUBLISHABLE_KEY` / `anon`) in the Flutter app, as it is public by design and protected by RLS;
- Automated reports without evidence of real-world impact;
- Denial-of-service (DoS) testing, spam, or social engineering attacks targeting users.
