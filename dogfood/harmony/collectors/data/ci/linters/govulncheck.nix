{systems, ...}: {
  config,
  lib,
  ...
}: {
  options.data = lib.attrsets.genAttrs systems (system: {
    ci.linters.govulncheck = with lib.types; {
      enable = lib.mkEnableOption "govulncheck";

      package = lib.options.mkPackageOption (config.synergy.mkPkgsForSystem system) "govulncheck" {};

      failIfVulnFound = lib.mkOption {
        type = types.bool;
        default = true;
        description = "Fail if any vulnerabilities are found.";
      };
    };
  });
}
