# bagel55/nixos

The owner's NixOS configuration. One machine runs it: `bagel-desktop-nixos`. The laptop is a Windows box; `bagel-laptop-nixos` is installed nowhere, so never build it or ask about it. Their desktop is Nitronic (`bagel55/nitronic`), an input in `flake.lock` and enabled in `modules/desktopEnvironments/nitronic.nix`. How sessions work with the owner, judge their work and report it is written once, in Nitronic's `CLAUDE.md`; read it there (or `gh api repos/bagel55/nitronic/contents/CLAUDE.md` when only this repo is checked out). It applies here too, with this repo's own facts below.

## What this repo is

The owner's machines as they want them: which apps, services and settings each machine has is theirs to decide, the way `Scope.md` holds what Nitronic is. Make the change asked, and anything it needs to work; something their machine uses (a package, a service, a module, a setting) is removed only when they ask for it or it's plainly dead (a module nothing imports, an option that no longer exists). Cleanup of dead code, files and docs is yours, done without asking.

## Hazards

- `update` on the machines pulls `main` from GitHub and switches to it (`modules/automation/update-command.nix`). What reaches `main` reaches their desktop on their next update; anything not on `main` is invisible. Work on `main`, merge `origin/main` before pushing, never rebase or force-push.
- Before pushing a change, build the desktop's system configuration (`nix build --no-link .#nixosConfigurations.bagel-desktop-nixos.config.system.build.toplevel`, in a fork or worker since it's large; Nitronic's packaging skill has the container's workarounds). A config that doesn't build fails their update.
- `update` runs `nix flake update` before it switches, so Nitronic's `main` reaches the owner on every update and `flake.lock` holds nothing back between updates (a service commits it back as "Auto backup"). Gating Nitronic work happens on Nitronic's `main` (its `CLAUDE.md` → Hazards). Move `flake.lock` by hand only when a change here needs a newer Nitronic.
- Author commits as `bagel55 <bagel55@users.noreply.github.com>`, with the session's attribution trailers.
