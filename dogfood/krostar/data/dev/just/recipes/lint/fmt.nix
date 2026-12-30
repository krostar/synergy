{
  data,
  lib,
  pkgs,
  units,
  ...
}:
units.harmony.lib.just.mkRecipe "linters" "lint-fmt" {
  treefmt-check = let
    cfg = data.${pkgs.stdenv.hostPlatform.system}.dev.formatters.treefmt;
  in {
    inherit (cfg) enable;
    groups = ["formatters"];
    parameters = ["*FILES"];
    recipe = "${lib.meta.getExe units.harmony.packages.treefmt} --ci {{ FILES }}";
  };
}
