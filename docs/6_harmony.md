# Harmony

Harmony is a set of opinionated development tools built with Synergy. It lives in this repository, under [`dogfood`](../dogfood), as two units:

- **`harmony`** provides the tools: collectors, dev shells, packages, configuration file generators, and typed options for linters, formatters and testers. Everything is disabled by default.
- **`krostar`** is the author's configuration of those tools: which linters are enabled, with which settings, and the `just` recipes running them. Use it as is, override parts of it, or ignore it and write your own.

Harmony is optional: nothing of it is loaded unless you ask for it.

## Enabling Harmony

Synergy being one of your flake inputs, it is a regular Synergy [dependency](./3_module-parameters.md). Its units must be allowed explicitly:

```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    synergy = {
      url = "github:krostar/synergy";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {synergy, ...} @ inputs:
    synergy.lib.mkFlake {
      inherit inputs;
      src = ./nix;
      eval = {
        # "harmony" alone for the tools, "krostar" to also get its configuration
        synergy.restrictDependenciesUnits.synergy = ["harmony" "krostar"];
      };
    };
}
```

## A development shell with linters and formatters

Reuse one of Harmony's dev shells (`base`, `nix`, `go`, `terraform`):

```nix
# nix/repo/devShells.nix
{deps, ...}: deps.synergy.result.devShells.harmony.nix
```

Then enable and tune the tools you want in a `data` module:

```nix
# nix/repo/data.nix
{
  ci.linters = {
    commitlint.enable = true;
    golangci-lint.enable = true;
  };

  dev.git-cliff.enable = true;
}
```

Entering the shell (`nix develop`) generates a `.justfile`, a `.editorconfig` and IntelliJ file watchers (`.idea/watcherTasks.xml`) at the root of the repository, as symbolic links that are added to `.gitignore`. From there:

```bash
just          # list the recipes
just fmt      # format
just lint     # run the enabled linters
just test     # run the enabled testers
just ci       # lint and test
```

This repository is configured exactly that way: see [`dogfood/repo`](../dogfood/repo).

## What is configurable

Options are declared under `ci` and `dev`; an unknown option is an error.

| Options             | Tools                                                                                                                                                                                                                          |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `ci.linters.<tool>` | `actionlint`, `alejandra`, `bashate`, `commitlint`, `deadnix`, `editorconfig-checker`, `flake-checker`, `golangci-lint`, `govulncheck`, `nixfmt`, `shellcheck`, `shellharden`, `statix`, `tflint`, `tofu`, `trivy`, `yamllint` |
| `ci.testers.<tool>` | `go`, `terraform`                                                                                                                                                                                                              |
| `dev.<tool>`        | `editorconfig`, `eza`, `formatters.treefmt`, `git-cliff`, `go`, `intellij-idea.file-watchers`, `just`, `nixago`, `sops`                                                                                                        |

Most tools follow the same shape: `enable`, and `settings` mirroring the configuration file of the tool. To browse the options and their documentation, read the files in [`dogfood/harmony/collectors/data`](../dogfood/harmony/collectors/data), or inspect the evaluated values:

```bash
nix eval .#_synergy.config.data.x86_64-linux.ci.linters.yamllint --json | jq .
```

## Additional collectors

With the `harmony` unit allowed, these module types are collected too:

| Module                                  | Flake output                             |
| --------------------------------------- | ---------------------------------------- |
| `nixosConfigurations`                   | `nixosConfigurations."<unit>.<name>"`    |
| `nixosModules`, `nixosProfiles`         | `nixosModules.<unit>-<name>`             |
| `darwinConfigurations`                  | `darwinConfigurations.<name>`            |
| `darwinModules`, `darwinProfiles`       | `darwinModules.<unit>-<name>`            |
| `homeConfigurations`                    | `homeConfigurations.<unit>-<name>`       |
| `homeModules`, `homeProfiles`           | `homeModules.<unit>-<name>`              |
| `diskoConfigurations`                   | `diskoConfigurations."<unit>.<name>"`    |
| `systemConfigurations` (system-manager) | `systemConfigs.<unit>-<name>`            |
| `dockerImages`                          | `packages.<system>.<unit>-docker-<name>` |
| `nixago`                                | none, see below                          |

Profiles are exposed below a `profiles` attribute of the matching modules output (`nixosModules.profiles.<unit>-<name>`).

## Generating configuration files

`deps.synergy.result.lib.harmony.nixago` renders configuration files from Nix data, validated against a schema, either into the Nix store (to give them to a tool with a flag) or into the repository through the dev shell. See its [README](../dogfood/harmony/lib/nixago/README.md).
