{
  data,
  lib,
  pkgs,
  ...
}: {
  enable = lib.mkDefault data.${pkgs.stdenv.hostPlatform.system}.ci.linters.golangci-lint.enable;
}
