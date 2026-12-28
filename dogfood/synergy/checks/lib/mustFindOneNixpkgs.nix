{
  pkgs,
  unit,
  ...
}: let
  formatJSON = (pkgs.formats.json {}).generate;
  inherit (pkgs.testers) testEqualContents;
  inherit (unit.lib) mustFindOneNixpkgs;
in
  testEqualContents {
    assertion = "lib.mustFindOneNixpkgs";
    actual = formatJSON "actual.json" [
      (builtins.tryEval (mustFindOneNixpkgs {})).success
      (mustFindOneNixpkgs {nixpkgs = 42;})
      (mustFindOneNixpkgs {
        nixpkgs = 42;
        foo = "abc";
      })
      (mustFindOneNixpkgs {
        nixpkgs-foo = 42;
        notnixpkgs = 44;
      })
      (mustFindOneNixpkgs {
        nixpkgs = 42;
        nixpkgs-foo = 43;
        nixpkgs-bar = 44;
      })
      (builtins.tryEval (mustFindOneNixpkgs {
        nixpkgs-foo = 43;
        nixpkgs-bar = 44;
      })).success
    ];

    expected = formatJSON "expected.json" [
      false
      42
      42
      42
      42
      false
    ];
  }
