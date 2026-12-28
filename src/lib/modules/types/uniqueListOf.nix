{lib}:
# This function behaves similarly to `lib.types.listOf`, but it ensures that all
# elements in the list are unique by removing duplicates, and sorts the result
# when its elements can be ordered (all strings, or all numbers); other
# elements (packages, attribute sets, ...) keep their definition order.
# The deduplication happens during the merge phase of module evaluation, making
# it safe to use across multiple module definitions.
#
# Arguments:
#   elemType - The type of elements that the list should contain
#              Can be any valid NixOS module system type (str, int, package, etc.)
#
# Example:
#     options.tags = lib.mkOption {
#       type = uniqueListOf lib.types.str;
#       default = [];
#     };
#
#     # Usage: tags = [ "web" "api" "web" "database" ];
#     # Result: [ "api" "database" "web" ]
#
# Merge Behavior:
#   When multiple definitions are provided across different modules, the type will:
#   1. collect all values from all definitions
#   2. merge them using the base listOf merge logic
#   3. remove duplicate elements using lib.lists.unique
#   4. sort the result for consistent ordering, when all elements are strings or all are numbers
let
  uniqueListOf = elemType: let
    listOf = lib.types.listOf elemType;
  in
    # extend the base type with unique list behavior
    # we inherit most properties but override specific ones for uniqueness
    listOf
    // {
      description = "list of unique ${lib.types.optionDescriptionPhrase (class: class == "noun" || class == "composite") elemType}";
      substSubModules = m: uniqueListOf (elemType.substSubModules m);

      merge = loc: defs: let
        # deduplication is applied after the base merge to ensure all values are collected first
        values = lib.lists.unique (listOf.merge loc defs);
        # nix can only order values of the same scalar type
        sortable = lib.lists.all builtins.isString values || lib.lists.all (v: builtins.isInt v || builtins.isFloat v) values;
      in
        if sortable
        then lib.lists.sort (a: b: a < b) values
        else values;
    };
in
  uniqueListOf
