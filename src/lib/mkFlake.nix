{super}:
# Main entry point of Synergy: evaluates a project and returns its flake
# outputs, ready to be returned by the `outputs` function of a flake.nix file.
#
# It is `modules.eval` followed by the extraction of the `flake` option, which
# collectors fill with the flake outputs.
#
# Parameters:
#   inputs - flake inputs attribute set (required)
#         the complete argument of the flake `outputs` function, `self` included;
#         inputs that are synergy projects are detected and used as dependencies
#
#   src - path to the directory containing the units (optional)
#         when null, nothing is loaded from the project itself
#
#   eval - nix module setting synergy options (optional, default: {})
#         evaluated together with the collectors; see `collectors/synergy.nix`
#         for the available options (systems, mkPkgsForSystem, export, ...)
#
#   collectors - list of nix modules used as collectors (optional)
#         replaces the built-in collectors of `src/collectors`;
#         collectors defined in units are loaded in addition to that list
#
# Example:
#     outputs = { synergy, ... } @ inputs: synergy.lib.mkFlake {
#       inherit inputs;
#       src = ./nix;
#     };
args:
(super.modules.eval args).config.flake
