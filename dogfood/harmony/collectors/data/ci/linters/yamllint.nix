{ systems, unit, ... }: { lib, ... }: {
  options.data = lib.attrsets.genAttrs systems (_: {
    ci.linters.yamllint = {
      enable = lib.mkEnableOption "yamllint";
      settings = lib.mkOption {
        type = lib.types.submodule {
          options =
            let
              toggleOrSubmodule =
                extraOptions:
                lib.types.nullOr (
                  lib.types.either
                    (lib.types.enum [
                      "enable"
                      "disable"
                      false
                    ])
                    (
                      lib.types.submodule {
                        options = {
                          level = lib.mkOption {
                            type = lib.types.nullOr (
                              lib.types.enum [
                                "error"
                                "warning"
                              ]
                            );
                            default = null;
                            description = "Level of the problems reported by this rule: `error` (default) or `warning`.";
                          };
                          ignore = lib.mkOption {
                            type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                            default = null;
                            description = "File patterns (gitignore syntax) this rule does not apply to, as a list or a newline-separated string.";
                          };
                          ignore-from-file = lib.mkOption {
                            type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                            default = null;
                            description = "File(s) containing the patterns (gitignore syntax) this rule does not apply to.";
                          };
                        }
                        // extraOptions;
                      }
                    )
                );
              toggleOnly = toggleOrSubmodule { };
            in
            {
              extends = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Configuration to extend: a configuration shipped with yamllint (`default`, `relaxed`) or the path of a configuration file.";
              };

              yaml-files = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf lib.types.str);
                default = null;
                description = "Patterns (gitignore syntax) of the files yamllint considers as YAML when listing directories.";
              };

              locale = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Locale passed to Python's `locale.setlocale`; it affects the `key-ordering` rule.";
              };

              ignore = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                default = null;
                description = "File patterns (gitignore syntax) to ignore, as a list or a newline-separated string. Cannot be used together with `ignore-from-file`.";
              };

              ignore-from-file = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
                default = null;
                description = "File(s) containing the patterns (gitignore syntax) to ignore. Cannot be used together with `ignore`.";
              };

              rules = lib.mkOption {
                type = lib.types.nullOr (
                  lib.types.submodule {
                    options = {
                      anchors = lib.mkOption {
                        type = toggleOrSubmodule {
                          forbid-undeclared-aliases = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Forbid aliases that reference an anchor that has not been declared (either not declared at all, or declared later in the document).";
                          };
                          forbid-duplicated-anchors = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Forbid duplications of a same anchor.";
                          };
                          forbid-unused-anchors = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Forbid anchors that are declared but not used anywhere in the document via an alias.";
                          };
                        };
                        default = null;
                        description = "Report duplicated anchors and aliases referencing undeclared anchors. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      braces = lib.mkOption {
                        type = toggleOrSubmodule {
                          forbid = lib.mkOption {
                            type = lib.types.nullOr (lib.types.either lib.types.bool (lib.types.enum [ "non-empty" ]));
                            default = null;
                            description = "Forbid flow mappings: `true` forbids them completely, `non-empty` forbids all of them except empty ones.";
                          };
                          min-spaces-inside = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Minimal number of spaces required inside braces.";
                          };
                          max-spaces-inside = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed inside braces.";
                          };
                          min-spaces-inside-empty = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Minimal number of spaces required inside empty braces.";
                          };
                          max-spaces-inside-empty = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed inside empty braces.";
                          };
                        };
                        default = null;
                        description = "Control the use of flow mappings or the number of spaces inside braces (`{` and `}`). Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      brackets = lib.mkOption {
                        type = toggleOrSubmodule {
                          forbid = lib.mkOption {
                            type = lib.types.nullOr (lib.types.either lib.types.bool (lib.types.enum [ "non-empty" ]));
                            default = null;
                            description = "Forbid flow sequences: `true` forbids them completely, `non-empty` forbids all of them except empty ones.";
                          };
                          min-spaces-inside = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Minimal number of spaces required inside brackets.";
                          };
                          max-spaces-inside = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed inside brackets.";
                          };
                          min-spaces-inside-empty = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Minimal number of spaces required inside empty brackets.";
                          };
                          max-spaces-inside-empty = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed inside empty brackets.";
                          };
                        };
                        default = null;
                        description = "Control the use of flow sequences or the number of spaces inside brackets (`[` and `]`). Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      colons = lib.mkOption {
                        type = toggleOrSubmodule {
                          max-spaces-before = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed before colons (use `-1` to disable).";
                          };
                          max-spaces-after = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed after colons (use `-1` to disable).";
                          };
                        };
                        default = null;
                        description = "Control the number of spaces before and after colons (`:`). Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      commas = lib.mkOption {
                        type = toggleOrSubmodule {
                          max-spaces-before = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed before commas (use `-1` to disable).";
                          };
                          min-spaces-after = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Minimal number of spaces required after commas.";
                          };
                          max-spaces-after = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed after commas (use `-1` to disable).";
                          };
                        };
                        default = null;
                        description = "Control the number of spaces before and after commas (`,`). Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      comments = lib.mkOption {
                        type = toggleOrSubmodule {
                          require-starting-space = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Require a space character right after the `#`.";
                          };
                          ignore-shebangs = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Ignore a shebang at the beginning of the file when `require-starting-space` is set.";
                          };
                          min-spaces-from-content = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Minimal number of spaces required between an inline comment and its preceding content.";
                          };
                        };
                        default = null;
                        description = "Control the position and formatting of comments. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      comments-indentation = lib.mkOption {
                        type = toggleOnly;
                        default = null;
                        description = "Force comments to be indented like content. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      document-end = lib.mkOption {
                        type = toggleOrSubmodule {
                          present = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "`true` when the document end marker is required, `false` when it is forbidden.";
                          };
                        };
                        default = null;
                        description = "Require or forbid the use of the document end marker (`...`). Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      document-start = lib.mkOption {
                        type = toggleOrSubmodule {
                          present = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "`true` when the document start marker is required, `false` when it is forbidden.";
                          };
                        };
                        default = null;
                        description = "Require or forbid the use of the document start marker (`---`). Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      empty-lines = lib.mkOption {
                        type = toggleOrSubmodule {
                          max = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of empty lines allowed in the document.";
                          };
                          max-start = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of empty lines allowed at the beginning of the file; takes precedence over `max`.";
                          };
                          max-end = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of empty lines allowed at the end of the file; takes precedence over `max`.";
                          };
                        };
                        default = null;
                        description = "Set a maximal number of allowed consecutive blank lines. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      empty-values = lib.mkOption {
                        type = toggleOrSubmodule {
                          forbid-in-block-mappings = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Prevent empty values in block mappings.";
                          };
                          forbid-in-flow-mappings = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Prevent empty values in flow mappings.";
                          };
                          forbid-in-block-sequences = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Prevent empty values in block sequences.";
                          };
                        };
                        default = null;
                        description = "Prevent nodes with empty content, which implicitly result in `null` values. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      float-values = lib.mkOption {
                        type = toggleOrSubmodule {
                          require-numeral-before-decimal = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Require floats to start with a numeral (e.g. `0.0` instead of `.0`).";
                          };
                          forbid-scientific-notation = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Forbid scientific notation.";
                          };
                          forbid-nan = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Forbid NaN (not a number) values.";
                          };
                          forbid-inf = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Forbid infinite values.";
                          };
                        };
                        default = null;
                        description = "Limit the permitted values for floating-point numbers. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      hyphens = lib.mkOption {
                        type = toggleOrSubmodule {
                          max-spaces-after = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal number of spaces allowed after hyphens.";
                          };
                        };
                        default = null;
                        description = "Control the number of spaces after hyphens (`-`). Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      indentation = lib.mkOption {
                        type = toggleOrSubmodule {
                          spaces = lib.mkOption {
                            type = lib.types.nullOr (lib.types.either lib.types.int (lib.types.enum [ "consistent" ]));
                            default = null;
                            description = "Indentation width in spaces: an integer, or `consistent` to allow any number as long as it remains the same within the file.";
                          };
                          indent-sequences = lib.mkOption {
                            type = lib.types.nullOr (
                              lib.types.either lib.types.bool (
                                lib.types.enum [
                                  "consistent"
                                  "whatever"
                                ]
                              )
                            );
                            default = null;
                            description = "Whether block sequences should be indented: `true`, `false`, `whatever` (either) or `consistent` (either, but the same within the file).";
                          };
                          check-multi-line-strings = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Whether to lint the indentation in multi-line strings.";
                          };
                        };
                        default = null;
                        description = "Control the indentation. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      key-duplicates = lib.mkOption {
                        type = toggleOrSubmodule {
                          forbid-duplicated-merge-keys = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Forbid the usage of multiple merge keys `<<`.";
                          };
                        };
                        default = null;
                        description = "Prevent multiple entries with the same key in mappings. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      key-ordering = lib.mkOption {
                        type = toggleOrSubmodule {
                          ignored-keys = lib.mkOption {
                            type = lib.types.nullOr (lib.types.listOf lib.types.str);
                            default = null;
                            description = "PCRE regexes of keys to ignore while checking the order.";
                          };
                        };
                        default = null;
                        description = "Enforce alphabetical ordering of keys in mappings (Unicode code point order unless `locale` is set). Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      line-length = lib.mkOption {
                        type = toggleOrSubmodule {
                          max = lib.mkOption {
                            type = lib.types.nullOr lib.types.int;
                            default = null;
                            description = "Maximal (inclusive) length of lines.";
                          };
                          allow-non-breakable-words = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Allow non-breakable words (without spaces inside) to overflow the limit, e.g. long URLs.";
                          };
                          allow-non-breakable-inline-mappings = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Implies `allow-non-breakable-words` and extends it to non-breakable words in inline mappings.";
                          };
                        };
                        default = null;
                        description = "Set a limit to lines length. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      new-line-at-end-of-file = lib.mkOption {
                        type = toggleOnly;
                        default = null;
                        description = "Require a new line character (`\n`) at the end of files. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      new-lines = lib.mkOption {
                        type = toggleOrSubmodule {
                          type = lib.mkOption {
                            type = lib.types.nullOr (
                              lib.types.enum [
                                "unix"
                                "dos"
                                "platform"
                              ]
                            );
                            default = null;
                            description = "`unix` enforces `\n`, `dos` enforces `\r\n`, `platform` infers the type from the system running yamllint.";
                          };
                        };
                        default = null;
                        description = "Force the type of new line characters. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      octal-values = lib.mkOption {
                        type = toggleOrSubmodule {
                          forbid-implicit-octal = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Prevent numbers starting with `0`.";
                          };
                          forbid-explicit-octal = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Prevent numbers starting with `0o`.";
                          };
                        };
                        default = null;
                        description = "Prevent values with octal numbers. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      quoted-strings = lib.mkOption {
                        type = toggleOrSubmodule {
                          quote-type = lib.mkOption {
                            type = lib.types.nullOr (
                              lib.types.enum [
                                "single"
                                "double"
                                "any"
                              ]
                            );
                            default = null;
                            description = "Allowed quotes: `single`, `double`, `consistent` or `any` (default).";
                          };
                          required = lib.mkOption {
                            type = lib.types.nullOr (lib.types.either lib.types.bool (lib.types.enum [ "only-when-needed" ]));
                            default = null;
                            description = "Whether quoting string values is required (`true`, default), not required (`false`), or only allowed when really needed (`only-when-needed`).";
                          };
                          allow-quoted-quotes = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Allow using disallowed quotes for strings with allowed quotes inside.";
                          };
                          check-keys = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Apply the rule to keys in mappings as well; by default it applies only to values.";
                          };
                          extra-required = lib.mkOption {
                            type = lib.types.nullOr (lib.types.listOf lib.types.str);
                            default = null;
                            description = "PCRE regexes of string values that must be quoted. Only usable with `required = false` or `required = \"only-when-needed\"`.";
                          };
                          extra-allowed = lib.mkOption {
                            type = lib.types.nullOr (lib.types.listOf lib.types.str);
                            default = null;
                            description = "PCRE regexes of string values allowed to be quoted, even with `required = \"only-when-needed\"`.";
                          };
                        };
                        default = null;
                        description = "Forbid string values that are not quoted, or prevent quoted strings that do not need quotes; can also enforce the type of quote used. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      trailing-spaces = lib.mkOption {
                        type = toggleOnly;
                        default = null;
                        description = "Forbid trailing spaces at the end of lines. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };

                      truthy = lib.mkOption {
                        type = toggleOrSubmodule {
                          allowed-values = lib.mkOption {
                            type = lib.types.nullOr (
                              lib.types.listOf (
                                lib.types.enum [
                                  "TRUE"
                                  "True"
                                  "true"
                                  "FALSE"
                                  "False"
                                  "false"
                                  "YES"
                                  "Yes"
                                  "yes"
                                  "NO"
                                  "No"
                                  "no"
                                  "ON"
                                  "On"
                                  "on"
                                  "OFF"
                                  "Off"
                                  "off"
                                ]
                              )
                            );
                            default = null;
                            description = "Truthy values that are ignored during linting.";
                          };
                          check-keys = lib.mkOption {
                            type = lib.types.nullOr lib.types.bool;
                            default = null;
                            description = "Whether to also check keys in mappings; set to `false` to check values only.";
                          };
                        };
                        default = null;
                        description = "Forbid non-explicitly typed truthy values other than the allowed ones, e.g. `YES` or `off`. Set to `\"enable\"` or `\"disable\"` (or `false`), or to an attribute set of options (which enables the rule).";
                      };
                    };
                  }
                );
                default = null;
                description = "Rules to enable or disable, with their level and options.";
              };
            };
        };
        description = "yamllint configuration.";
        apply =
          settings:
          let
            rules = builtins.mapAttrs (
              _: rule:
              if builtins.isAttrs rule then lib.attrsets.filterAttrs (_: option: option != null) rule else rule
            ) (lib.attrsets.filterAttrs (_: rule: rule != null) (settings.rules or { }));
          in
          unit.lib.attrsets.removeNullOrEmptyAttrs settings
          // lib.attrsets.optionalAttrs (rules != { }) { inherit rules; };
      };
    };
  });
}
