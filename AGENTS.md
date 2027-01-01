# Vellum

## Agent skills

### Issue tracker

Issues live in GitHub Issues on `CPT-Dawn/Vellum`, managed via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default vocabulary: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.

## Commands

```sh
cargo build --workspace --release          # what ships; release vellumd must stay < 640 KiB
cargo build --workspace                    # before tests: e2e suites run the built vellumd
cargo test --workspace --all-targets       # unit + headless-Sway e2e + lightness gates
cargo clippy --workspace --all-targets -- -D warnings
cargo fmt --all --check
cargo deny check
bash -c 'source docs/demo/sandbox.sh; vellum set dusk.jpg; grim -o HEADLESS-1 /tmp/shot.png; demo_stop'  # try it without touching the desktop
```

Release: merge the open release PR (`release-pr.yml` keeps it current) and push the signed tag it names; security fixes release themselves (CONTRIBUTING.md, Releases). By hand: bump `version` in the root `Cargo.toml`, `cargo update -w`, add a CHANGELOG section and compare link, commit `chore(release): vX.Y.Z, ...`, then `git tag -s vX.Y.Z -m "Vellum X.Y.Z: ..."` and `git push origin main vX.Y.Z`. `release.yml` builds both tarballs, creates the GitHub Release and pushes `vellum` and `vellum-bin` to the AUR. Watch it with `gh run watch <id> --exit-status`. The AUR RPC can lag behind; check `https://aur.archlinux.org/cgit/aur.git/plain/.SRCINFO?h=vellum`. `vellum-git` is not part of the release: its PKGBUILD is `packaging/aur-git/PKGBUILD` and the `aur-git.yml` workflow (manual, `publish=true`) pushes it to the AUR, only when that PKGBUILD changes (it follows main by itself).

Live smoke on the real desktop: back up `~/.local/state/vellum`, `vellum kill`, run `target/release/vellumd`, exercise it, then kill it, restore the State files and run `vellum status`, which auto-starts `/usr/bin/vellumd` again. Hyprland here uses a Lua config, so `hyprctl dispatch exec` fails.

<!-- gantry:begin: gantry init writes this section; edit outside it -->
## Gantry

- Agent-first: agents write, review, land and maintain the code here. The owner decides what the product does and does not read the code, so what no check proves, nobody has checked. A rule that matters is a check whose failure says the fix, and prose holds only what a check can't.
- The next agent starts cold and copies the code it finds. Keep one way to do each thing: a change moves every caller, deletes the path it replaces, and corrects the docs and comments that describe it. Keep an old path only for released builds, saved data or outside users that need it, and say which.
- Tests: take the expected value from the spec, never from what the code returns, and see each new test fail without its change. Loosening, skipping or deleting a check to get to green needs a reason from the spec, in the commit.
- Gate: `cargo fmt --all --check && cargo clippy --workspace --all-targets --locked -- -D warnings && cargo test --workspace --locked`
- Verify: `cargo fmt --all --check && cargo clippy --workspace --all-targets --locked -- -D warnings && cargo test --workspace --locked && cargo build --release --workspace --locked && cargo deny check`
- Work is done when the gate passes. The verify is the full run: once, after review, before the push.
- Hooks: Gantry's hooks watch every tool call. A command they refuse says why: do what it says, never work around it.
- Lab: this repo declares no stacks or devices, so it takes no devlab lease.
<!-- gantry:end -->
