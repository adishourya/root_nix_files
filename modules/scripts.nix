# Small commands of my own, on PATH system-wide.
{ pkgs, ... }:

let
  # `gens`: pick NixOS generations in fzf (Tab to mark several) and delete them, then rewrite the
  # boot menu and optionally free the space. The default boot generation and the running one are
  # never offered: Nix refuses to delete the first, and the second is what you're standing on.
  gens = pkgs.writeShellApplication {
    name = "gens";
    runtimeInputs = with pkgs; [ fzf jq coreutils gnugrep ];
    text = ''
      profile=/nix/var/nix/profiles/system
      running=$(readlink -f /run/current-system)

      # one line per deletable generation: number, date, kernel, and a note
      list=$(nixos-rebuild list-generations --json | jq -r --arg running "$running" --arg profile "$profile" '
        .[] | select(.current | not)
        | .generation as $g
        | [ ($g | tostring), .date, "linux " + .kernelVersion,
            (if $g == 1 then "first install" else "" end) ]
        | @tsv' | while IFS=$'\t' read -r g date kernel note; do
          [ "$(readlink -f "$profile-$g-link")" = "$running" ] && continue
          printf '%-4s  %s  %-14s  %s\n' "$g" "$date" "$kernel" "$note"
        done)

      if [ -z "$list" ]; then
        echo "Nothing to delete: only the default and the running generation are left."
        exit 0
      fi

      picked=$(printf '%s\n' "$list" | fzf --multi --reverse --height=60% \
        --header=$'Tab marks, Enter deletes the marked ones, Esc quits\n(the default and the running generation aren\'t listed)' \
        --preview="nix store diff-closures /run/current-system $profile-{1}-link 2>/dev/null | head -60" \
        --preview-label=' compared with the running system ' \
        | cut -d' ' -f1) || exit 0
      [ -n "$picked" ] || exit 0

      echo "Deleting generation(s): $(tr "\n" " " <<< "$picked")"
      # shellcheck disable=SC2086
      sudo nix-env --profile "$profile" --delete-generations $picked

      echo "Rewriting the boot menu..."
      sudo "$profile/bin/switch-to-configuration" boot

      read -rp "Free the disk space now (nix-collect-garbage)? [y/N] " answer
      if [[ $answer == [yY]* ]]; then
        sudo nix-collect-garbage
      else
        echo "Skipped; run 'sudo nix-collect-garbage' later to free it."
      fi
    '';
  };
in
{
  environment.systemPackages = [ gens ];
}
