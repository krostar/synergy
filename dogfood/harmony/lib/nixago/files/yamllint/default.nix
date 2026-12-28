{
  lib,
  unit,
  ...
}: data: pkgs: let
  engines = unit.lib.nixago.engines pkgs;
  output = "yamllint.yaml";
in {
  inherit data output;
  apply = data: let
    ignore = data.ignore or null;
    ignoreFromFile = data."ignore-from-file" or null;
    patterns =
      if ignore == null
      then []
      else if builtins.isString ignore
      then builtins.filter (pattern: pattern != "") (lib.strings.splitString "\n" ignore)
      else ignore;
  in
    if ignoreFromFile != null
    then data
    else data // {ignore = lib.lists.unique (patterns ++ [output]);};
  engine = engines.cue {
    files = [./schema.cue];
  };
}
