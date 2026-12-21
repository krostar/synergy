{
  unit,
  systems,
  ...
}: {lib, ...}: {
  options.data = lib.attrsets.genAttrs systems (_: {
    ci.linters.commitlint = {
      enable = lib.mkEnableOption "commitlint";
      settings = lib.mkOption {
        type = lib.types.submodule {
          options = {
            extends = lib.mkOption {
              type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
              default = null;
              example = lib.literalExpression ''[ "@commitlint/config-conventional" ]'';
              description = "Shareable configuration(s) to extend; either a single string or a list of strings.";
            };

            plugins = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf (lib.types.either lib.types.str (lib.types.attrsOf lib.types.raw)));
              default = null;
              example = lib.literalExpression ''[ "commitlint-plugin-jira-rules" ]'';
              description = "List of plugins to load; resolvable ids or inline plugin objects with a `rules` attribute.";
            };

            rules = lib.mkOption {
              type = lib.types.nullOr (lib.types.attrsOf lib.types.raw);
              default = null;
              example = lib.literalExpression ''
                {
                  "body-leading-blank" = [ 1 "always" ];
                  "type-enum" = [ 2 "always" [ "build" "chore" "ci" "docs" "feat" "fix" "perf" "refactor" "revert" "style" "test" ] ];
                }
              '';
              description = ''
                Rules to apply. The value is an attribute set where keys are rule names
                and values are lists in the format [Level, Applicable, Value].
                - Level: 0 (disable), 1 (warn), 2 (error)
                - Applicable: "always" or "never"
                - Value: The expected value for the rule (string, int, list of strings, etc.)
              '';
            };

            parserPreset = lib.mkOption {
              type = lib.types.nullOr (
                lib.types.either lib.types.str (
                  lib.types.submodule {
                    options = {
                      name = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                      };
                      path = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                      };
                      parserOpts = lib.mkOption {
                        type = lib.types.nullOr lib.types.raw;
                        default = null;
                        description = "Options passed to the conventional-commits parser.";
                      };
                      parser = lib.mkOption {
                        type = lib.types.nullOr lib.types.raw;
                        default = null;
                        description = "Parser to use instead of the preset's default one.";
                      };
                      presetConfig = lib.mkOption {
                        type = lib.types.nullOr lib.types.raw;
                        default = null;
                        description = "Configuration passed to the conventional-changelog preset.";
                      };
                    };
                  }
                )
              );
              default = null;
              example = "conventional-changelog-atom";
              description = "The parser preset to use; either a preset name string or an object with name/path/parserOpts/parser/presetConfig fields.";
            };

            formatter = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              example = "@commitlint/format";
              description = "The formatter to use for the output.";
            };

            helpUrl = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "URL to display for help with format errors.";
            };

            defaultIgnores = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = null;
              description = "If `false`, default commit messages (merge, revert, etc.) are not ignored.";
            };

            ignores = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf lib.types.str);
              default = null;
              example = lib.literalExpression ''[ "(WIP)" ]'';
              description = "List of strings or regex patterns. Matching commits will be ignored.";
            };

            prompt = lib.mkOption {
              type = lib.types.nullOr (
                lib.types.submodule {
                  options = {
                    settings = lib.mkOption {
                      type = lib.types.nullOr (
                        lib.types.submodule {
                          options = {
                            scopeEnumSeparator = lib.mkOption {
                              type = lib.types.nullOr lib.types.str;
                              default = null;
                              description = "Separator used between multiple scopes.";
                            };
                            enableMultipleScopes = lib.mkOption {
                              type = lib.types.nullOr lib.types.bool;
                              default = null;
                              description = "Whether more than one scope can be selected.";
                            };
                            useExclamationMark = lib.mkOption {
                              type = lib.types.nullOr lib.types.bool;
                              default = null;
                              description = "Whether breaking changes are marked with `!` in the header.";
                            };
                          };
                        }
                      );
                      default = null;
                    };
                    messages = lib.mkOption {
                      type = lib.types.nullOr (lib.types.attrsOf lib.types.str);
                      default = null;
                      description = "Prompt messages, keyed by message id.";
                    };
                    questions = lib.mkOption {
                      type = lib.types.nullOr (lib.types.attrsOf lib.types.raw);
                      default = null;
                      description = "Prompt questions, keyed by question name (type, scope, subject, ...); each has description, messages, enum and emojiInHeader.";
                    };
                  };
                }
              );
              default = null;
              description = "Interactive prompt configuration used by @commitlint/prompt and @commitlint/cz-commitlint.";
            };
          };
        };
        apply = unit.lib.attrsets.removeNullOrEmptyAttrs;
      };
    };
  });
}
