{
  lib,
  pkgs,
  unit,
  ...
}: let
  formatJSON = (pkgs.formats.json {}).generate;
  inherit (pkgs.testers) testEqualContents;
  inherit (unit.lib.modules.types) uniqueListOf;
in
  testEqualContents {
    assertion = "lib.modules.types.uniqueListOf";
    actual =
      formatJSON "actual.json"
      (lib.evalModules {
        modules = [
          {
            options.hello = lib.mkOption {
              type = uniqueListOf lib.types.str;
            };
          }
          {
            options.sets = lib.mkOption {
              type = uniqueListOf (lib.types.attrsOf lib.types.int);
            };
          }
          {sets = [{b = 2;} {a = 1;}];}
          {sets = [{b = 2;}];}
          {hello = ["d"];}
          {hello = ["a" "b" "c"];}
          {hello = [];}
          {hello = ["b" "c" "a"];}
        ];
      })
      .config;

    expected = formatJSON "expected.json" {
      hello = ["a" "b" "c" "d"];
      sets = [{b = 2;} {a = 1;}];
    };
  }
