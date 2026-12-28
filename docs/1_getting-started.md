# Getting Started with Synergy

This tutorial will walk you through setting up Synergy in a new project and creating your first organized modules.

## Prerequisites

- Nix with flakes enabled
- a git repository: as with any flake, files must be known to git (`git add`) to be seen

## Step 1: initialize your project

Create a new directory for your project:

```bash
mkdir my-synergy-project
cd my-synergy-project
```

## Step 2: create your flake

Create a `flake.nix` file with Synergy:

```nix
# flake.nix
{
  description = "My project using Synergy";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    synergy.url = "github:krostar/synergy";
  };

  outputs = {synergy, ...} @ inputs:
    synergy.lib.mkFlake {
      inherit inputs;
      src = ./nix; # This is where we'll put our organized code
    };
}
```

## Step 3: create your source directory structure

Create the directory structure that Synergy will use:

```bash
mkdir -p nix/foo
mkdir -p nix/bar
```

## Step 4: create your first package

Let's create a simple package in the `foo` unit:

```nix
# nix/foo/packages/hello-world.nix
{pkgs, ...}:
pkgs.writeShellScriptBin "hello-world" ''
  echo "Hello from Synergy!"
''
```

## Step 5: create your first development environment

Now create a development environment that uses your package:

```nix
# nix/bar/devShells.nix
{
  pkgs,
  units,
  ...
}:
pkgs.mkShellNoCC {
  nativeBuildInputs = [
    units.foo.packages.hello-world
  ];
}
```

## Step 6: test your setup

Now let's test that everything works:

```bash
# See what Synergy has automatically created
nix flake show

# Expected output:
# ├───devShells
# │   ├───aarch64-darwin
# │   │   ├───default: development environment
# │   └───x86_64-linux
# │       ├───default: development environment
# └───packages
#     ├───aarch64-darwin
#     │   ├───foo-hello-world: package
#     └───x86_64-linux
#         ├───foo-hello-world: package
```

Two things to notice:

- outputs are prefixed with the name of their unit: the `hello-world` package of the `foo` unit is exposed as `foo-hello-world`;
- as this project defines a single development environment, it is exposed as `default`.

## Step 7: try your packages

Build and run your package:

```bash
# Build and run the hello world script
nix run .#foo-hello-world

# Build a package to see the result
nix build .#foo-hello-world
./result/bin/hello-world
```

Enter your development environment:

```bash
# Enter the default development environment
nix develop .#
hello-world
exit
```

## Next step

Continue to [Loading Sources](./2_loading-sources.md) to learn more about how Synergy discovers and loads your modules.
