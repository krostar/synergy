{
  config,
  flake,
  lib,
  synergy-lib,
  synergy-sources,
  ...
}: let
  cfg = config.synergy;
in {
  options = {
    flake = lib.mkOption {
      type = lib.types.submodule {freeformType = with lib.types; lazyAttrsOf raw;};
      description = "attributes that should be exposed to flake ; its the equivalent of the 'outputs' attribute in a flake.nix file";
      default = {};
    };

    synergy = {
      load = lib.mkOption {
        type = with lib.types; (functionTo raw);
        description = "function receiving the module's configuration and a Nixpkgs instance which returns the final Synergy configuration ; see mkResult";
        internal = true;
        readOnly = true;
      };

      loaded = lib.mkOption {
        type = with lib.types; (attrsOf raw);
        description = "result of calling the `load` function";
        default = {
          systemless = cfg.load config null;
          systemized = lib.attrsets.genAttrs cfg.systems (system: (cfg.load config cfg.pkgs.${system}));
        };
        internal = true;
        readOnly = true;
      };

      result = lib.mkOption {
        type = with lib.types; (attrsOf raw);
        description = "synergy sources evaled config";
        default = {
          systemless = cfg.loaded.systemless.result;
          systemized = builtins.mapAttrs (_: v: v.result) cfg.loaded.systemized;
        };
        internal = true;
        readOnly = true;
      };

      dependencies = lib.mkOption {
        type = with lib.types; (attrsOf raw);
        description = "results of the synergy dependencies (flake inputs that are synergy projects), keeping only the inputs and units listed in `restrictDependenciesUnits`";
        default = {
          systemless = cfg.loaded.systemless.dependencies;
          systemized = builtins.mapAttrs (_: v: v.dependencies) cfg.loaded.systemized;
        };
        apply = deps: let
          filter = set:
            builtins.mapAttrs (inputName: input: builtins.mapAttrs (_: units: builtins.removeAttrs units (lib.lists.subtractLists cfg.restrictDependenciesUnits.${inputName} (builtins.attrNames units))) input.result) (
              builtins.removeAttrs set (lib.lists.subtractLists (builtins.attrNames cfg.restrictDependenciesUnits) (builtins.attrNames set))
            );
        in {
          systemless = filter deps.systemless;
          systemized = builtins.mapAttrs (_: filter) deps.systemized;
        };
        internal = true;
        readOnly = true;
      };

      restrictDependenciesUnits = lib.mkOption {
        type = with lib.types; (attrsOf (listOf str));
        description = "mapping of dependency names (as defined in the flake inputs) to the list of their units allowed to contribute to this project: only the `collectors` and `data` modules of those units are loaded; a dependency that is not listed contributes nothing; this does not restrict the `deps` module parameter";
        default = {};
      };

      collectors = lib.mkOption {
        type = with lib.types // synergy-lib.modules.types; attrsOfAnyDepthOf deferredModule;
        description = "collectors loaded after the initial module evaluation: the ones defined in the `collectors` modules of the units, and of the allowed units of dependencies";
        default = (builtins.mapAttrs (_: modules: (modules.collectors or {})) cfg.dependencies.systemless) // (cfg.result.systemless.collectors or {});
        apply = collectors: lib.attrsets.collect lib.trivial.isFunction collectors;
      };

      collected = lib.mkOption {
        type = with lib.types;
          attrsOf (submodule {
            options = {
              systemless = lib.mkOption {
                type = bool;
                default = false;
              };
              systemized = lib.mkOption {
                type = bool;
                default = false;
              };
            };
          });
        description = "set by collectors to declare which modules they collect, and from which result (systemless or systemized)";
        default = {};
        internal = true;
      };

      mkPkgsForSystem = lib.mkOption {
        type = with lib.types; nullOr (functionTo pkgs);
        description = "function receiving a system and returning the nixpkgs instance (pkgs argument) provided to systemized modules; by default the nixpkgs flake input is used as is";
        default = system: (synergy-lib.mustFindOneNixpkgs flake.inputs).legacyPackages.${system};
      };

      pkgs = lib.mkOption {
        type = with lib.types; lazyAttrsOf raw;
        description = "nixpkgs instance of each system, as built by `mkPkgsForSystem`; it is the `pkgs` argument of systemized modules, and collectors can use it to declare options depending on packages";
        default = lib.attrsets.genAttrs cfg.systems cfg.mkPkgsForSystem;
        defaultText = lib.literalExpression "lib.attrsets.genAttrs config.synergy.systems config.synergy.mkPkgsForSystem";
        readOnly = true;
      };

      export = lib.mkOption {
        type = with lib.types; attrsOf (functionTo raw);
        description = "functions replacing how collectors expose their results as flake outputs, by collector name";
        default = {};
        example = lib.literalExpression ''{export = {lib = v: v.synergy;};}'';
      };

      systems = lib.mkOption {
        type = with lib.types; listOf str;
        description = "systems for which systemized modules are instantiated";
        default = ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];
      };
    };

    assertions = lib.mkOption {
      type = with lib.types;
        listOf (submodule {
          options = {
            assertion = lib.mkOption {type = bool;};
            message = lib.mkOption {type = str;};
          };
        });
      description = "This option allows modules to express conditions that must hold for the evaluation of the synergy configuration to succeed, along with associated error messages for the user.";
      default = [];
      internal = true;
    };

    warnings = lib.mkOption {
      internal = true;
      default = [];
      type = with lib.types; listOf str;
      example = ["The `foo' service is deprecated and will go away soon!"];
      description = "This option allows modules to show warnings to users during the evaluation of the system configuration.";
      apply = warnings: builtins.map (warning: "synergy: ${warning}") warnings;
    };
  };

  config = {
    flake._synergy = {
      config = builtins.removeAttrs config ["_module" "assertions" "flake" "warnings"];
      units = builtins.attrNames synergy-sources;
      inherit (cfg) load;
    };

    synergy.collected.collectors.systemless = true;

    assertions = lib.lists.flatten (
      lib.attrsets.mapAttrsToList (_: v: v) (
        lib.attrsets.filterAttrs (_: v: !v.assertion) (
          builtins.mapAttrs (name: module: {
            assertion = !module.systemless && !module.systemized || !module.systemless && module.systemized || module.systemless && !module.systemized;
            message = "module ${name} must use either systemized or systemless output but not both";
          })
          cfg.collected
        )
      )
    );

    warnings = let
      notCollected = lib.lists.subtractLists (builtins.attrNames cfg.collected) (builtins.attrNames cfg.result.systemless);
      impacted = lib.lists.flatten (
        (lib.attrsets.mapAttrsToList (k: v: builtins.map (vv: "${vv}.${k}") v))
        (lib.attrsets.filterAttrs (k: _: lib.lists.any (vv: vv == k) notCollected) ( # keep only modules that are not collected
          builtins.mapAttrs (_: v: builtins.attrNames v) cfg.result.systemless # {module = [units...]}
        ))
      );
    in
      lib.lists.optional (builtins.length notCollected > 0) ''

        the following modules were not collected by any collectors:
        ${lib.strings.concatStringsSep "\n" (builtins.sort builtins.lessThan (builtins.map (v: "- ${v}") impacted))}
        consider defining a collector for those modules to enforce their types and test their usage'';
  };
}
