{
  systems,
  unit,
  ...
}: {lib, ...}: let
  textProcessor = lib.types.submodule {
    options = {
      pattern = lib.mkOption {
        type = lib.types.str;
        description = "Regex for matching a text to replace.";
      };
      replace = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Replacement text.";
      };
      replace_command = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Command that will be run for replacing the matched text; the text is passed on stdin and replaced by the command output. Ignored when `replace` is set.";
      };
    };
  };

  linkParser = lib.types.submodule {
    options = {
      pattern = lib.mkOption {
        type = lib.types.str;
        description = "Regex for finding links in the commit message.";
      };
      href = lib.mkOption {
        type = lib.types.str;
        description = "The string used to generate the link URL.";
      };
      text = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "The string used to generate the link text.";
      };
    };
  };

  commitParser = lib.types.submodule {
    options = {
      sha = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "SHA1 of the commit to match.";
      };
      message = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Regex for matching the commit message.";
      };
      body = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Regex for matching the commit body.";
      };
      footer = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Regex for matching the commit footer.";
      };
      group = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Group of the commit.";
      };
      default_scope = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Default scope of the commit, used when the commit has no scope.";
      };
      scope = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Commit scope for overriding the default scope.";
      };
      skip = lib.mkOption {
        type = lib.types.nullOr lib.types.bool;
        default = null;
        description = "Whether to skip the matched commits.";
      };
      continue = lib.mkOption {
        type = lib.types.nullOr lib.types.bool;
        default = null;
        description = "Whether to keep parsing with the following parsers after this one matches, letting a commit be processed by multiple parsers in order.";
      };
      field = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Field name of the commit to match the regex against (e.g. `author.name`).";
      };
      pattern = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Regex for matching the value of `field`.";
      };
    };
  };

  remote = lib.types.submodule {
    options = {
      owner = lib.mkOption {
        type = lib.types.str;
        description = "Owner (username) of the remote.";
      };
      repo = lib.mkOption {
        type = lib.types.str;
        description = "Repository name.";
      };
      token = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Access token for the remote.";
      };
      api_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Remote API URL.";
      };
      http_timeout = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "HTTP request timeout for remote metadata fetches, as a duration (e.g. `60s`). Defaults to 30 seconds.";
      };
      native_tls = lib.mkOption {
        type = lib.types.nullOr lib.types.bool;
        default = null;
        description = "Whether to load the TLS certificates from the platform's native certificate store.";
      };
    };
  };
in {
  options.data = lib.attrsets.genAttrs systems (_: {
    dev.git-cliff = {
      enable = lib.mkEnableOption "git-cliff";
      settings = lib.mkOption {
        description = "Content of the git-cliff configuration file (cliff.toml).";
        type = lib.types.submodule {
          options = {
            changelog = lib.mkOption {
              default = null;
              description = "Configuration values about changelog generation.";
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  header = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Header template rendered and added to the beginning of the changelog.";
                  };
                  header_marker = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Marker written after a dynamic changelog header, used by `--prepend` to remove the previously rendered header. Set to an empty string to disable.";
                  };
                  body = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Body template rendered for each release in the changelog.";
                  };
                  footer = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Footer template rendered and added to the end of the changelog.";
                  };
                  trim = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Remove leading and trailing whitespaces from the templates.";
                  };
                  render_always = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Render the body template even when there are no releases to process.";
                  };
                  format = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Format the rendered changelog as Markdown. Only takes effect when the output is Markdown (stdout or a `.md` file).";
                  };
                  postprocessors = lib.mkOption {
                    type = lib.types.nullOr (lib.types.listOf textProcessor);
                    default = null;
                    description = "An array of regex based postprocessors to modify the changelog before outputting.";
                  };
                  output = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Output file path.";
                  };
                };
              });
            };

            git = lib.mkOption {
              default = null;
              description = "Configuration values about git.";
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  processing_order = lib.mkOption {
                    type = lib.types.nullOr (lib.types.listOf (lib.types.enum ["commit_preprocessors" "split_commits" "conventional_commits" "commit_parsers" "link_parsers"]));
                    default = null;
                    description = "Custom processing order for the commit transformation steps. If unset, the legacy processing behavior is preserved.";
                  };
                  conventional_commits = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Parse commits according to the conventional commits specification.";
                  };
                  require_conventional = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Require all commits to be conventional. Takes precedence over `filter_unconventional`.";
                  };
                  filter_unconventional = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Exclude commits that do not match the conventional commits specification from the changelog.";
                  };
                  split_commits = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Split commits on newlines, treating each line as an individual commit.";
                  };
                  commit_preprocessors = lib.mkOption {
                    type = lib.types.nullOr (lib.types.listOf textProcessor);
                    default = null;
                    description = "An array of regex based parsers to modify commit messages prior to further processing.";
                  };
                  commit_parsers = lib.mkOption {
                    type = lib.types.nullOr (lib.types.listOf commitParser);
                    default = null;
                    description = "An array of regex based parsers for extracting data from the commit message: assigns commits to groups, optionally sets their scope or skips them.";
                  };
                  protect_breaking_commits = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Prevent commits having the `BREAKING CHANGE:` footer from being excluded by commit parsers.";
                  };
                  link_parsers = lib.mkOption {
                    type = lib.types.nullOr (lib.types.listOf linkParser);
                    default = null;
                    description = "An array of regex based parsers to extract links from the commit message and add them to the commit's context.";
                  };
                  filter_commits = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Exclude commits that are not matched by any commit parser.";
                  };
                  fail_on_unmatched_commit = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Fail on a commit that is not matched by any commit parser.";
                  };
                  tag_pattern = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Regex to select git tags that represent releases.";
                  };
                  skip_tags = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Regex to select git tags that do not represent proper releases.";
                  };
                  ignore_tags = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Regex to exclude git tags after applying the `tag_pattern`.";
                  };
                  count_tags = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Regex to count matched tags.";
                  };
                  limit_tags = lib.mkOption {
                    type = lib.types.nullOr lib.types.ints.unsigned;
                    default = null;
                    description = "Limit the number of tags to process. `0` is equivalent to not setting a limit.";
                  };
                  use_branch_tags = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Include only the tags that belong to the current branch.";
                  };
                  topo_order = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Order releases topologically instead of chronologically.";
                  };
                  topo_order_commits = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Order commits topologically (like `git log --topo-order`) instead of chronologically.";
                  };
                  sort_commits = lib.mkOption {
                    type = lib.types.nullOr (lib.types.enum ["newest" "oldest"]);
                    default = null;
                    description = "How to order commits in each group/release within the changelog.";
                  };
                  limit_commits = lib.mkOption {
                    type = lib.types.nullOr lib.types.ints.unsigned;
                    default = null;
                    description = "Limit the total number of commits included in the changelog.";
                  };
                  recurse_submodules = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Read submodule commits.";
                  };
                  include_paths = lib.mkOption {
                    type = lib.types.nullOr (lib.types.listOf lib.types.str);
                    default = null;
                    description = "Glob patterns: include related commits with changes at the specified paths.";
                  };
                  exclude_paths = lib.mkOption {
                    type = lib.types.nullOr (lib.types.listOf lib.types.str);
                    default = null;
                    description = "Glob patterns: exclude unrelated commits with changes at the specified paths.";
                  };
                };
              });
            };

            remote = lib.mkOption {
              default = null;
              description = "Configuration values about remote.";
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  offline = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "Run in offline mode: no external calls or requests are made, despite a remote being configured.";
                  };
                  github = lib.mkOption {
                    type = lib.types.nullOr remote;
                    default = null;
                    description = "GitHub remote.";
                  };
                  gitlab = lib.mkOption {
                    type = lib.types.nullOr remote;
                    default = null;
                    description = "GitLab remote.";
                  };
                  gitea = lib.mkOption {
                    type = lib.types.nullOr remote;
                    default = null;
                    description = "Gitea remote.";
                  };
                  bitbucket = lib.mkOption {
                    type = lib.types.nullOr remote;
                    default = null;
                    description = "Bitbucket remote.";
                  };
                  azure_devops = lib.mkOption {
                    type = lib.types.nullOr remote;
                    default = null;
                    description = "Azure DevOps remote.";
                  };
                };
              });
            };

            bump = lib.mkOption {
              default = null;
              description = "Configuration values about bump version.";
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  features_always_bump_minor = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "When `true`, a feature always triggers a minor version update. When `false`, a feature triggers a patch version update if the major version is 0, a minor version update otherwise.";
                  };
                  breaking_always_bump_major = lib.mkOption {
                    type = lib.types.nullOr lib.types.bool;
                    default = null;
                    description = "When `true`, a breaking change always triggers a major version update (including from version 0 to 1). When `false`, a breaking change triggers a minor version update if the major version is 0, a major version update otherwise.";
                  };
                  initial_tag = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Initial version of the project, used when no tags are found. Defaults to `0.1.0`.";
                  };
                  custom_major_increment_regex = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Custom regex pattern for major version increments, checked against the commit type only.";
                  };
                  custom_minor_increment_regex = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Custom regex pattern for minor version increments, checked against the commit type only.";
                  };
                  no_increment_regex = lib.mkOption {
                    type = lib.types.nullOr lib.types.str;
                    default = null;
                    description = "Regex pattern for commit types that should not increment the version, checked against the commit type only.";
                  };
                  bump_type = lib.mkOption {
                    type = lib.types.nullOr (lib.types.enum ["major" "minor" "patch"]);
                    default = null;
                    description = "Force to always bump in major, minor or patch.";
                  };
                };
              });
            };
          };
        };
        default = {};
        apply = unit.lib.attrsets.removeNullOrEmptyAttrs;
      };
    };
  });
}
