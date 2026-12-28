{
  systems,
  unit,
  ...
}: {lib, ...}: {
  options.data = lib.attrsets.genAttrs systems (_: {
    ci.linters.editorconfig-checker = {
      enable = lib.mkEnableOption "editorconfig-checker";
      settings = lib.mkOption {
        type = lib.types.submodule {
          options = {
            Version = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Expected editorconfig-checker version; the tool exits with an error when it differs from the binary version.";
            };
            Verbose = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = null;
              description = "Enable verbose output.";
            };
            Format = lib.mkOption {
              type = lib.types.nullOr (lib.types.enum ["default" "codeclimate" "gcc" "github-actions"]);
              default = null;
              description = "Output format.";
            };
            Debug = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = null;
              description = "Enable debug output.";
            };
            IgnoreDefaults = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = null;
              description = "Ignore the default exclude patterns.";
            };
            SpacesAfterTabs = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = null;
              description = "Allow spaces after tabs in indentation (mixed indentation).";
            };
            NoColor = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = null;
              description = "Disable colored output.";
            };
            Exclude = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf lib.types.str);
              default = null;
              description = "Regular expressions for files to exclude from checking.";
            };
            AllowedContentTypes = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf lib.types.str);
              default = null;
              description = "Additional content types to check (added to the defaults).";
            };
            PassedFiles = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf lib.types.str);
              default = null;
              description = "Explicit list of files, directories or glob patterns to check instead of auto-discovering files.";
            };
            Disable = lib.mkOption {
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  Charset = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Disable charset check.";
                  };
                  EndOfLine = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Disable end-of-line check.";
                  };
                  Indentation = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Disable indentation check.";
                  };
                  IndentSize = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Disable indent size check.";
                  };
                  InsertFinalNewline = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Disable insert-final-newline check.";
                  };
                  TrimTrailingWhitespace = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Disable trim-trailing-whitespace check.";
                  };
                  MaxLineLength = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Disable max-line-length check.";
                  };
                };
              });
              default = null;
              description = "Selectively disable individual checks.";
            };
          };
        };
        default = {};
        description = "editorconfig-checker configuration.";
        apply = unit.lib.attrsets.removeNullOrEmptyAttrs;
      };
    };
  });
}
