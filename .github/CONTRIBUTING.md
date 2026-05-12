# Contributing a driver

Thank you for considering a driver PR. The whole point of `hugin-drivers`
is that anyone can extend it, so this guide is meant to be short and
unblock you, not gate you.

## Two paths

### A. Through Hugin (recommended)

1. Open the workbench at <https://hugin.sourceful-labs.net/workbench.html>.
2. Sign in with GitHub. Pair an agent on your network (or pick remote
   mode if your device is behind a NAT).
3. Scan, probe a few registers, let AI draft, test against the live
   device, hit **Submit as PR**.

The workbench forks this repo to your account, commits the `.lua`
file, regenerates `manifest.json`, and opens a PR with your name on
the commit. The PR template (below) is pre-filled.

### B. Open a PR directly

If you'd rather skip the workbench (you have the driver in hand, the
device works, you know the register map):

1. Fork this repo.
2. Drop the driver at `drivers/<your_id>.lua` matching the
   [authoring guide](https://hugin.sourceful-labs.net/docs/authoring.html).
3. Run `go run ./cmd/driverrepo -write-manifest` to regenerate
   `manifest.json` (CI rejects out-of-date manifests).
4. Open a PR. Use the template below.

## What we look for in a driver PR

- **Real hardware tested.** Either via the workbench (which records
  test runs) or with a `tested_models = { "GW8KN-ET", ... }` line and
  a one-paragraph note in the PR about what you verified.
- **Sign convention obeyed.** Positive watts = power into the site
  at the grid meter boundary. PV is always negative, battery charging
  is positive, EV charging is positive, grid import is positive. The
  [authoring guide](https://hugin.sourceful-labs.net/docs/authoring.html#sign-convention)
  has the full table.
- **One driver per file.** Don't bundle "an inverter and a meter
  living in the same SunSpec block" into one driver. Two devices →
  two drivers, even if they share a TCP socket.
- **No copy-paste from proprietary SDKs.** Register maps from vendor
  manuals are fine — those are reference docs. Lifting code straight
  from a vendor's closed-source integration is not.

## What we don't require

- A CLA. Drivers are MIT-licensed; your authorship is on the commit.
- "Tests" beyond the live-device verification. There's no synthetic
  test harness — yet (it's on the roadmap).
- Conformance to a style guide beyond what gopher-lua parses. Format
  for readability.

## Reviewer responsibilities (for maintainers)

- Verify the manifest CI passes.
- Skim the Lua for obvious sign-flip mistakes (PV emitted positive,
  battery discharge as positive, etc.).
- If the contributor tested on real hardware, trust them. The whole
  library compounds on trust + GitHub identity.
- Merge in roughly the order PRs arrive. No "this one waits for that
  one" gating unless they conflict on `manifest.json`.

## Questions

Open an issue or message a maintainer on the Sourceful
[community Discord](https://github.com/srcfl/hugin-drivers#community)
(coming soon).
