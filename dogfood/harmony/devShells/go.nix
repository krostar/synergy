{
  data,
  unit,
  pkgs,
  ...
}: let
  cfg = data.${pkgs.stdenv.hostPlatform.system};
in
  unit.devShells.base.overrideAttrs (_: prev: {
    nativeBuildInputs =
      prev.nativeBuildInputs
      ++ [cfg.dev.go.package]
      ++ (with pkgs; [
        binsider
        cyclonedx-gomod
        gops
        gotools
      ]);
  })
