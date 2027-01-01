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

Release: nothing to do. `security-release.yml` releases security fixes the same day and everything else weekly, and merging the release PR (`release-pr.yml` keeps it current) releases that day. A major version waits for the owner to merge that PR: never merge it for them. Never bump the version on `main` yourself: an untagged version there is released at once. CONTRIBUTING.md, Releases, has the undo, the dry run and the way to release by hand. The AUR RPC can lag behind; check `https://aur.archlinux.org/cgit/aur.git/plain/.SRCINFO?h=vellum`. `vellum-git` is separate: run `aur-git.yml` (`publish=true`) only when `packaging/aur-git/PKGBUILD` changes (it follows main by itself).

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
