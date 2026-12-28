{lib}:
# Finds the nixpkgs flake input to use when the configuration does not
# explicitly say how to instantiate nixpkgs (see `synergy.mkPkgsForSystem`).
#
# Resolution order:
# 1. the input named exactly "nixpkgs", if any
# 2. otherwise, the only input named "nixpkgs-*"
# 3. otherwise (none, or several "nixpkgs-*" candidates), throw
#
# Examples:
#   { nixpkgs = a; nixpkgs-stable = b; }            -> a
#   { nixpkgs-unstable = a; }                       -> a
#   { nixpkgs-stable = a; nixpkgs-unstable = b; }   -> throws (ambiguous)
#   { flake-utils = a; }                            -> throws (not found)
inputs: let
  candidates = builtins.attrNames (
    lib.attrsets.filterAttrs (name: _: lib.strings.hasPrefix "nixpkgs-" name) inputs
  );

  hint = "set `synergy.mkPkgsForSystem` to choose how nixpkgs is instantiated";
in
  inputs.nixpkgs or (
    if builtins.length candidates == 1
    then inputs.${builtins.head candidates}
    else if candidates == []
    then builtins.throw "synergy: no flake input named 'nixpkgs' or 'nixpkgs-*' was found; add one, or ${hint}"
    else builtins.throw "synergy: no flake input is named 'nixpkgs' and several are named 'nixpkgs-*' (${lib.strings.concatStringsSep ", " candidates}); ${hint}"
  )
