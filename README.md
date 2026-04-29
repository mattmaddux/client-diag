# client-diag

Small, self-contained diagnostic scripts I send to end users to gather
information when I can't drive their machine myself. Each script is meant
to be runnable with no install step, produces a single report file, and
gives clear instructions to a non-technical user.

## Scripts

- **`scripts/site-diag.sh`** — macOS. Diagnoses why a website is
  unreachable. Checks system clock, DNS resolution against multiple
  resolvers, ping/traceroute, full `curl -v` for both HTTPS and HTTP,
  and TLS certificate details. Writes
  `~/Desktop/<host>-report.txt`.

  Usage on the user's machine:
  ```sh
  bash ~/Downloads/site-diag.sh example.com
  ```

## Distribution

Hand-deliver each script as appropriate for the situation:

- **Email attachment** — most reliable, works everywhere, no network
  dependency.
- **GitHub Pages** — for repeat use. Avoid `raw.githubusercontent.com`,
  which is blocked or unreliable in some regions (notably PRC).
- **Personal CDN / object storage** — most reliable for users behind
  restrictive networks.

## Conventions

- Bash, targeting tools that ship by default on the target OS (no
  Homebrew, no `coreutils`, etc.).
- Take the subject (host, file, etc.) as a positional argument; print
  usage and exit if missing.
- Write a single timestamped report to `~/Desktop/` so the user can find
  it and email it back without hunting.
- Print clear "what to do next" instructions at the end.
