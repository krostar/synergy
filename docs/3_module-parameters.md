# Module Parameters: what's available in your modules

When Synergy loads your modules, it automatically provides a set of parameters that give you access to all units, modules, configuration data, and more. This guide shows you exactly what's available and how to use each parameter.

## Overview

Every Synergy module function receives these parameters:

```nix
{
  # Core Nix ecosystem
  lib, # nixpkgs library functions
  pkgs, # nixpkgs packages (for systemized modules only)
  # Depending on your project
  data, # Shared configuration data
  unit, # Other modules in the same unit
  units, # Modules from all units in your project
  # External dependencies
  deps, # Synergy modules from other projects
  # For advanced use-cases
  flake, # Details about your flake
  results, # All evaluated results
  systems, # Systems the project is evaluated for
  synergy-lib, # Synergy's internal utilities
}: {}
```

## Core parameters

### `lib` - nixpkgs library functions

The standard nixpkgs library with all the utility functions you're used to.

### `pkgs` - nixpkgs packages

The nixpkgs package set for the current system.

Every module is loaded once without any system ("systemless"), and once per supported system ("systemized"). Which of those results is used depends on the collector reading the module: `packages` and `devShells` are systemized, `lib` and `overlays` are systemless.

**Note:** `pkgs` is only available in systemized modules. A systemless module asking for `pkgs` fails with an explicit error.

## Project structure parameters

### `data` - shared configuration data

A global configuration space where modules can share data, settings, and coordination information. Perfect for configuration that needs to be consistent across modules, even across projects.

`data` is fed by the `data` module of every unit (a `data.nix` file or a `data/` directory), and by the `data` modules of external dependencies. All definitions are merged with the NixOS module system, so a value can be given a default in one place (`lib.mkDefault`) and overridden in another.

The `data` module is systemized: the parameter is keyed by system.

```nix
# nix/shared/data.nix
{
  registry = "registry.example.com";
}
```

```nix
# nix/backend/packages/image.nix
{
  data,
  pkgs,
  ...
}:
pkgs.writeText "registry" data.${pkgs.stdenv.hostPlatform.system}.registry
```

The `data` module is collected during evaluation like any other module, but is re-injected as a parameter of all modules: watch out for infinite recursion when a `data` module reads `data`.

### `unit` - same unit modules

Access other modules within the same unit.

**Example structure:**

```
src/
└── backend/
    ├── packages.nix
    ├── devShells.nix
    └── checks.nix
```

**Usage:**

For example, the devShells module can reference packages using `unit.packages.mypkg`.

### `units` - all project modules

Access modules from any unit in your project. Great for sharing utilities, reusing packages, or creating composed solutions.

**Example structure:**

```
src/
├── backend/
│   └── packages.nix
└── frontend/
    ├── packages.nix
    └── devShells.nix
```

**Usage:**

Here the devShells module can reference the frontend packages using `units.frontend.packages.mypkg`,
but also the backend packages using `units.backend.packages.mypkg`.

## External dependencies

### `deps` - external synergy projects

Access modules from other Synergy-based projects listed in your flake inputs. This enables powerful composition and reuse across projects.

**Flake setup:**

```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    synergy.url = "github:krostar/synergy";

    mycompanysharedstuff = {
      url = "github:myorg/stuff";
      inputs.synergy.follows = "synergy";
    };
  };

  outputs = {synergy, ...} @ inputs:
    synergy.lib.mkFlake {
      inherit inputs; # dependencies will be detected automatically from inputs
      src = ./nix;
    };
}
```

**Usage:**

A dependency is reached with `deps.<input>.result.<module>.<unit>`.

Say the `mycompanysharedstuff` input exposes a unit "sre" with a devShells module called "nix";
then one could re-use it (or even extend it) using `deps.mycompanysharedstuff.result.devShells.sre.nix`.

```nix
# nix/web/devShells.nix
{
  pkgs,
  deps,
  ...
}:
deps.mycompanysharedstuff.result.devShells.sre.nix.overrideAttrs (_: prev: {
  nativeBuildInputs =
    prev.nativeBuildInputs
    ++ (with pkgs; [
      mkpasswd
      sops
    ]);
})
```

## Advanced parameters

### `flake` - details about your flake

- `flake.inputs`: the flake inputs, without `self`
- `flake.outputs`: the flake itself (`self`)
- `flake.source`: source information of the flake (`self.sourceInfo`)
- `flake.synergies`: the inputs that are Synergy projects

### `results` - all evaluated results

The complete evaluation, as `results.systemless.<module>.<unit>` and `results.systemized.<system>.<module>.<unit>`. It is the way for a systemless module to reach a systemized one (for instance a `lib` function that needs a package).

### `systems` - supported systems

The list of systems the project is evaluated for, see [Configuration](./5_configuration.md).

### `synergy-lib` - synergy library

The functions Synergy itself is built with. The most useful one in a project is `synergy-lib.autoimport`, to keep loading a directory from a `default.nix` file (see [Loading Sources](./2_loading-sources.md)).

## Next Steps

Now that you understand what parameters are available in your modules, learn about [Collectors](./4_collectors-and-flake-outputs.md) to understand how Synergy aggregates your modules into flake outputs.
