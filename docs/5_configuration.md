# Configuration

Everything is configured from the single `mkFlake` call of your `flake.nix`.

## `mkFlake` arguments

```nix
synergy.lib.mkFlake {
  inputs = inputs; # required: all the flake inputs, including `self`
  src = ./nix; # directory holding your units
  eval = {}; # a nix module setting the options below
  collectors = []; # replaces the built-in collectors (rarely needed)
}
```

- **`inputs`** must be the complete argument of the flake `outputs` function. Inputs that are themselves Synergy projects are detected automatically and become [dependencies](./3_module-parameters.md).
- **`src`** is optional: without it, nothing is loaded from the project itself, only from dependencies.
- **`eval`** is a regular nix module (an attribute set, or a function receiving `config`, `lib`, ...), evaluated together with the collectors.
- **`collectors`** defaults to the built-in collectors; prefer defining additional collectors in a unit, see [Collectors](./4_collectors-and-flake-outputs.md).

## Options

All of them are set through `eval`.

### `synergy.systems`

List of systems the systemized modules are evaluated for.

Default: `["x86_64-linux" "aarch64-linux" "aarch64-darwin"]`.

### `synergy.mkPkgsForSystem`

Function receiving a system and returning the nixpkgs instance given to modules as `pkgs`.

By default, Synergy uses the flake input named `nixpkgs` (or, without it, the only input named `nixpkgs-*`) as is, and fails with an explicit message when it cannot choose. Set this option to configure nixpkgs or apply overlays:

```nix
eval = {config, ...}: {
  synergy.mkPkgsForSystem = system:
    import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [config.overlays.myunit.myoverlay];
    };
};
```

`config.overlays.<unit>.<name>` are the overlays defined in your `overlays` modules.

### `synergy.pkgs` (read-only)

The result of `mkPkgsForSystem` for each system, as `synergy.pkgs.<system>`. Useful in collectors.

### `synergy.export`

Functions replacing how collectors name their flake outputs, one per collector. See [Customizing outputs](./4_collectors-and-flake-outputs.md#customizing-outputs).

### `synergy.restrictDependenciesUnits`

Controls which units of your Synergy dependencies can contribute to your project, that is, which of their `collectors` and `data` modules are loaded. It maps an input name to a list of unit names:

```nix
eval = {
  synergy.restrictDependenciesUnits.mycompanysharedstuff = ["sre"];
};
```

Default: `{}`. Nothing from a dependency is loaded unless it is listed here.

This does not restrict the `deps` module parameter: any module of any dependency can always be referenced explicitly with `deps.<input>.result.<module>.<unit>`.

### `data`

The shared configuration data, usually defined by `data` modules in your units, can also be set here. It is keyed by system: `data.<system>.<...>`.

## Inspecting the evaluation

The evaluated configuration is exposed as the `_synergy` flake output:

```bash
# the files loaded from the project
nix eval .#_synergy.config.synergy.loaded.systemless.sources --json | jq .

# the value of an option
nix eval .#_synergy.config.synergy.systems
```
