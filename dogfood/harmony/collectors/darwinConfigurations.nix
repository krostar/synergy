_: {
  config,
  lib,
  ...
}: {
  options.darwinConfigurations = lib.mkOption {
    type = with lib.types; attrsOf (attrsOf raw);
    default = config.synergy.result.systemless.darwinConfigurations or {};
    readOnly = true;
  };

  config = let
    cfg = config.darwinConfigurations;
    export =
      config.synergy.export.darwinConfigurations
      or (
        # configurations are exposed under their own name, whatever the unit: the same name in two units is an error
        c: let
          names = lib.lists.concatMap builtins.attrNames (builtins.attrValues c);
          duplicates = lib.lists.unique (builtins.filter (name: lib.lists.count (n: n == name) names > 1) names);
        in
          lib.trivial.throwIf (duplicates != [])
          "darwinConfigurations defined in more than one unit: ${lib.strings.concatStringsSep ", " duplicates}; rename them or set `synergy.export.darwinConfigurations`"
          (lib.attrsets.mergeAttrsList (builtins.attrValues c))
      );
    output = export cfg;
  in {
    synergy.collected.darwinConfigurations.systemless = true;
    flake = lib.mkIf (output != {}) {darwinConfigurations = output;};
  };
}
