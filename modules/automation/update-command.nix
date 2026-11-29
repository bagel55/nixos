{ pkgs, ... }:
let
  # Shared rebuild step: rebuild this machine (flake output = hostname) with
  # `nixos-rebuild <action>`, hide routine noise, then list what changed.
  rebuildWith = action: ''
    repo=/etc/nixos
    host=$(cat /proc/sys/kernel/hostname)
    old=$(readlink -f /run/current-system)

    # Lines that show up on every rebuild and say nothing useful.
    noise='^lsblk: /dev/mapper/|os-prober will be executed|Its output will be used to detect bootable|^Checking switch inhibitors|^setting up /etc|^reloading user units|^restarting the following user units|^restarting sysinit-reactivation|^the following new units were started|^\[Permissions\]|^\[INFO\] Triggering git-push|^Done\. The new configuration is'

    echo ":: Rebuilding $host"
    set +o errexit
    sudo nixos-rebuild ${action} --flake "$repo#$host" "''${extra[@]}" 2>&1 | grep --line-buffered -vE "$noise"
    status=''${PIPESTATUS[0]}
    set -o errexit
    if [ "$status" -ne 0 ]; then
      echo ":: Rebuild FAILED (exit $status)"
      exit "$status"
    fi

    echo ":: What changed"
    nvd diff "$old" ${if action == "boot" then "/nix/var/nix/profiles/system" else "/run/current-system"} | grep -vE '^(<<<|>>>) ' || true
  '';
  rebuild = rebuildWith "switch";

  # `--main`: build Nitronic from its main branch instead of the `stable` tag, to try a
  # new build before it's marked stable. flake.lock keeps pointing at stable.
  parseArgs = ''
    extra=()
    for arg in "$@"; do
      case "$arg" in
        --main) extra=(--override-input nitronic github:bagel55/nitronic)
                echo ":: Using Nitronic from main (not stable)" ;;
        *) echo "unknown option: $arg (only --main)"; exit 2 ;;
      esac
    done
  '';

  pullAndUpdate = ''
    echo ":: Pulling config from GitHub"
    sudo git -C /etc/nixos pull --rebase --quiet

    echo ":: Updating flake inputs"
    sudo nix flake update --flake /etc/nixos
  '';

  # `update` from any directory: pull config, update flake inputs, rebuild.
  # The git-push-on-rebuild service then commits and pushes the new flake.lock.
  update = pkgs.writeShellApplication {
    name = "update";
    runtimeInputs = with pkgs; [ git nix nixos-rebuild nvd gnugrep ];
    text = ''
      ${parseArgs}
      ${pullAndUpdate}
      ${rebuild}
    '';
  };

  # `update-boot`: same as `update`, but the new system only takes over on the
  # next reboot (for desktop switches and other changes that shouldn't go live
  # under a running session). Activation doesn't run until then, so push the
  # new flake.lock now instead of waiting for it.
  update-boot = pkgs.writeShellApplication {
    name = "update-boot";
    runtimeInputs = with pkgs; [ git nix nixos-rebuild nvd gnugrep ];
    text = ''
      ${parseArgs}
      ${pullAndUpdate}
      ${rebuildWith "boot"}
      sudo systemctl start git-push-on-rebuild.service || true
      echo ":: Reboot to apply"
    '';
  };

  # `upgrade` from any directory: rebuild this machine from /etc/nixos as-is.
  # No pull, no flake update: local edits are kept, versions stay pinned.
  upgrade = pkgs.writeShellApplication {
    name = "upgrade";
    runtimeInputs = with pkgs; [ nixos-rebuild nvd gnugrep ];
    text = ''
      ${parseArgs}
      ${rebuild}
    '';
  };
in
{
  environment.systemPackages = [ update update-boot upgrade ];
}
