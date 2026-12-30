{systems, ...}: {
  config,
  lib,
  ...
}: {
  options.data = lib.attrsets.genAttrs systems (system: let
    pkgs = config.synergy.pkgs.${system};
  in {
    ci.linters.govulncheck = with lib.types; {
      enable = lib.mkEnableOption "govulncheck";

      package = lib.mkOption {
        type = types.package;
        default = pkgs.govulncheck.override {
          buildGoLatestModule = pkgs.buildGoModule.override {go = config.data.${system}.dev.go.package;};
        };
        defaultText = lib.literalMD "`pkgs.govulncheck`, built with `dev.go.package`";
        description = "The govulncheck package to use; govulncheck cannot load a module requiring a go newer than the one it is built with.";
      };

      failIfVulnFound = lib.mkOption {
        type = types.bool;
        default = true;
        description = "Fail if any vulnerabilities are found.";
      };
    };
  });
}
