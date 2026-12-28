# Collectors and flake outputs: from modules to flake results

Collectors are Synergy's key piece that transforms your organized modules into clean, usable flake outputs. This guide explains how collectors work, what outputs they create, and how to customize them or write your own.

## The big picture: collectors create outputs

A collector is a *nix module* (as in the NixOS module system) that reads the results of the *synergy modules* of one type across all units, checks their type, transforms them, and exposes them as *flake outputs*.

A module type nobody collects is not exposed anywhere; Synergy prints a warning listing those modules.

## Naming of outputs

A flake output is a flat list of names, while Synergy organizes things by unit. By default, collectors prefix each name with its unit, joined with a dash:

```
nix/backend/packages/api.nix    →   packages.<system>.backend-api
nix/tools/lib/version.nix       →   lib.tools-version
```

This can be changed for each collector, see [Customizing outputs](#customizing-outputs).

## Built-in collectors

They map to the official flake schema.

| Module      | Systemized | Default flake output               |
| ----------- | ---------- | ---------------------------------- |
| `checks`    | yes        | `checks.<system>.<unit>-<name>`    |
| `devShells` | yes        | `devShells.<system>.<unit>-<name>` |
| `formatter` | yes        | `formatter.<system>`               |
| `lib`       | no         | `lib.<unit>-<name>`                |
| `overlays`  | no         | `overlays.<unit>-<name>`           |
| `packages`  | yes        | `packages.<system>.<unit>-<name>`  |

Details worth knowing:

- **`checks`** can be nested as deep as needed, every level is joined in the name (`checks/lib/foo.nix` in unit `backend` is `backend-lib-foo`). A module returning a list of derivations gets one check per element, named by its index.
- **`devShells`**: a `devShells.nix` file returning a single shell is named `<unit>-default`. When the whole project defines exactly one shell, it is exposed as `default` only, so that `nix develop` works without argument.
- **`formatter`**: the flake schema allows a single formatter, so only one unit can define it.
- **`overlays`** are exposed, not applied: `pkgs` is built from the nixpkgs input as is. To apply overlays to the `pkgs` given to your modules, set `synergy.mkPkgsForSystem` (see [Configuration](./5_configuration.md)).

Two more built-in collectors do not produce any flake output:

- **`data`** merges the `data` modules and provides the result as the `data` [module parameter](./3_module-parameters.md).
- **`collectors`** loads the collectors defined in your units, see below.

## Customizing outputs

Each collector accepts a function to replace its default naming, under `synergy.export.<collector>`. It receives the collected results (`<unit>.<name>`, below `<system>` for systemized collectors) and returns the flake output.

```nix
# flake.nix
synergy.lib.mkFlake {
  inherit inputs;
  src = ./nix;
  eval = {
    # expose the packages of the "backend" unit without prefix, and nothing else
    synergy.export.packages = builtins.mapAttrs (_system: units: units.backend);
  };
}
```

## Writing a collector

Put it in a `collectors` module of any unit: it is loaded automatically.

A collector file is a synergy module (it receives the usual [module parameters](./3_module-parameters.md), without `pkgs`) returning a nix module. A collector must:

- declare which results it reads with `synergy.collected.<module>.systemized` (or `systemless`), which also silences the "not collected" warning;
- usually declare an option to type-check what it collects;
- set `flake.<output>`.

```nix
# nix/tools/collectors/scripts.nix
_: {
  config,
  lib,
  ...
}: {
  options.scripts = lib.mkOption {
    type = with lib.types; attrsOf (attrsOf (attrsOf package));
    default = builtins.mapAttrs (_system: modules: modules.scripts or {}) config.synergy.result.systemized;
    readOnly = true;
  };

  config = {
    synergy.collected.scripts.systemized = true;

    # scripts.<system>.<unit>-<name>
    flake.scripts =
      builtins.mapAttrs (
        _system: units:
          lib.attrsets.concatMapAttrs (
            unit: lib.attrsets.mapAttrs' (name: lib.attrsets.nameValuePair "${unit}-${name}")
          )
          units
      )
      config.scripts;
  };
}
```

Any `nix/<unit>/scripts/<name>.nix` file is now exposed as `scripts.<system>.<unit>-<name>`.

Inside a collector:

- `config.synergy.result.systemless.<module>.<unit>` and `config.synergy.result.systemized.<system>.<module>.<unit>` hold the results of your modules;
- `config.synergy.pkgs.<system>` is the nixpkgs instance of a system;
- the `synergy-lib` argument gives access to Synergy's library (`synergy-lib.attrsets.liftChildren "-"` is what built-in collectors use to prefix names).

The built-in collectors in [`src/collectors`](../src/collectors) are short and make good templates.

To replace the built-in collectors altogether, give your own list of nix modules to `mkFlake` with the `collectors` argument.

## Collectors from Harmony

[Harmony](./6_harmony.md) ships more collectors, for outputs that are not part of the official flake schema (NixOS, nix-darwin and home-manager configurations, docker images, ...).

## Debugging collectors and outputs

`nix repl` is your best ally.

```bash
nix-repl> :lf .               # load your flake
outputs._synergy.config       # every option of every collector
outputs._synergy.config.synergy.result.systemized.SYSTEM.MODULE.UNIT
```

## Next Steps

See [Configuration](./5_configuration.md) for everything `mkFlake` accepts.
