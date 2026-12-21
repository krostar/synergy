{
  lib,
  pkgs,
  units,
  ...
}: {
  renovate = {
    enable = true;
    recipe = lib.meta.getExe (pkgs.writeShellApplication {
      name = "renovate-diff";

      runtimeInputs = [units.harmony.packages.renovate-diff pkgs.jq pkgs.renovate];
      checkPhase = "";

      text = ''
        renovate-config-validator

        diff="$(renovate-diff)"

        # dependencies renovate could not check (e.g. missing GitHub token): warn, do not fail
        skipped="$(echo "$diff" | jq -r 'select(.skipReason != null) | "[" + .plugin + "] " + .source + ": skipped " + .name + " " + (.currentVersion // "?") + " (" + .skipReason + ")"')"
        if [ "$skipped" != "" ]; then
          >&2 echo "$skipped"
        fi

        updates="$(echo "$diff" | jq -r 'select(.newVersion != null) | "[" + .plugin + "] " + .source + ": newer " + .updateType + " for " + .name + " " + .currentVersion + " -> " + .newVersion')"
        if [ "$updates" == "" ]; then
          exit 0
        fi

        echo "$updates"
        exit 1
      '';
    });
  };
}
