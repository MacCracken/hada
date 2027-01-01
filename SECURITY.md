# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in hada, please report it
responsibly through **GitHub Security Advisories**:

1. Go to the [Security tab](../../security/advisories) of this repository.
2. Click **"Report a vulnerability"**.
3. Fill in the details and submit.

**Do not open a public issue for security vulnerabilities.**

## Response Timeline

| Action | Target |
|---|---|
| Acknowledgement | Within **48 hours** |
| Initial assessment | Within **5 business days** |
| Fix for critical severity | Within **14 days** |
| Fix for high severity | Within **30 days** |
| Fix for moderate/low severity | Next scheduled release |

## Scope

This policy covers the hada library and its command. Files from others are the main risk, and these promises hold for them. A way around one of them is a vulnerability:

- **Images** may be hostile, such as a small file that claims to be a huge picture. Reading one ends with an image or an error, within limits: 256 MB for the file, 256 MB of memory for
  its texels, and 8192 texels a side.
- **Rules** (`hada.cyml`) and the note of what was made (`hada.state`) may be hostile as well. `hada build` writes only to the folder of the rules and below it, and through no link, and
  starts no program. `--outside` and `--programs` allow these two, and then the rules can do what they like with them.
- **Names** of files are shown without what a terminal takes as an order, and a report is JSON whatever they are.

What is by design, and no vulnerability: a computed texture is a program, so building someone else's runs their code. Rules can name images anywhere that you can read, and the files
made of them stay in the folder. And whoever can change the folder while hada works in it can do all that hada can.

Every release is fuzzed with damaged images, rules, states and folders. The last audit is [docs/audit/2026-12-31-audit.md](docs/audit/2026-12-31-audit.md).

Vulnerabilities in dependencies should be reported to the respective upstream projects.

## Disclosure

We follow coordinated disclosure. Once a fix is released, we will publish a
security advisory crediting the reporter (unless anonymity is requested).
