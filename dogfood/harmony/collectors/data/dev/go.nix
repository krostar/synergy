{systems, ...}: {
  config,
  lib,
  ...
}: {
  options.data = lib.attrsets.genAttrs systems (system: {
    dev.go.package = lib.options.mkPackageOption config.synergy.pkgs.${system} "go" {
      extraDescription = "It is the go of the `go` dev shell, and the default for the tooling depending on go.";
    };
  });
}
