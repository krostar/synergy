{lib}:
# Merges a list of attribute sets recursively.
#
# For each attribute name, depending on the values found in the list:
#   single value: returned as is
#   only lists: concatenated, duplicates removed
#   only attribute sets: merged recursively; when one of them is a module
#     system value (it has a `_type`, like `lib.mkIf`), they are wrapped in
#     `lib.modules.mkMerge` instead, and derivations are never merged
#   anything else (mixed types, scalars, derivations): the last value wins
#
# Examples:
#   recursiveMerge [{ list = [1]; } { list = [2]; }]
#   => { list = [1 2]; }
#
#   recursiveMerge [{ a.b = 1; } { a.c = 2; }]
#   => { a = { b = 1; c = 2; }; }
#
# initially based on https://stackoverflow.com/a/54505212
let
  recursiveMerge = attrList: let
    mergingFunction = attrPath:
      builtins.zipAttrsWith (
        attrName: values:
          if lib.lists.tail values == []
          then lib.lists.head values
          else if lib.lists.all builtins.isList values
          then lib.lists.unique (lib.lists.concatLists values)
          else if (lib.lists.all builtins.isAttrs values) && !(lib.lists.any lib.attrsets.isDerivation values)
          then
            if lib.lists.any (builtins.hasAttr "_type") values
            then lib.modules.mkMerge values
            else (mergingFunction (attrPath ++ [attrName]) values)
          else lib.lists.last values
      );
  in
    mergingFunction [] attrList;
in
  recursiveMerge
