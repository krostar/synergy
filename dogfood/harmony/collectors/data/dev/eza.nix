{
  unit,
  systems,
  ...
}: {lib, ...}: {
  options.data = lib.attrsets.genAttrs systems (_: {
    dev.eza = lib.mkOption {
      type = lib.types.submodule {
        options = let
          styleSubmodule = lib.types.submodule {
            options = {
              foreground = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Foreground colour: a colour name (e.g. `Red`, `LightBlue`), a `#rrggbb` or `#rgb` hex value, or a 0-255 colour code; `none` clears it.";
              };
              background = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Background colour: a colour name (e.g. `Red`, `LightBlue`), a `#rrggbb` or `#rgb` hex value, or a 0-255 colour code; `none` clears it.";
              };
              is_bold = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style is bold.";
              };
              is_dimmed = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style is dimmed.";
              };
              is_italic = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style is italic.";
              };
              is_underline = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style is underlined.";
              };
              is_blink = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style is blinking.";
              };
              is_reverse = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style has reversed colours.";
              };
              is_hidden = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style is hidden.";
              };
              is_strikethrough = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style is struck through.";
              };
              prefix_with_reset = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = null;
                description = "Whether this style always starts with a reset code, clearing any remaining style artifacts.";
              };
            };
          };
          nullOrStyle = lib.types.nullOr styleSubmodule;
          fileIconStyleSubmodule = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                filename = lib.mkOption {
                  type = nullOrStyle;
                  default = null;
                  description = "Style for the file name.";
                };
                icon = lib.mkOption {
                  type = lib.types.nullOr (
                    lib.types.submodule {
                      options = {
                        glyph = lib.mkOption {
                          type = lib.types.nullOr lib.types.str;
                          default = null;
                          description = "Icon glyph (a single character).";
                        };
                        style = lib.mkOption {
                          type = nullOrStyle;
                          default = null;
                          description = "Style for the icon.";
                        };
                      };
                    }
                  );
                  default = null;
                  description = "Icon override.";
                };
              };
            }
          );
        in {
          colourful = lib.mkOption {
            type = lib.types.nullOr lib.types.bool;
            default = null;
            description = "Whether the theme is colourful (eza uses it to bold the totals of its code statistics output).";
          };

          filekinds = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  normal = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for regular files.";
                  };
                  directory = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for directories.";
                  };
                  symlink = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for symbolic links.";
                  };
                  pipe = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for named pipes.";
                  };
                  block_device = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for block devices.";
                  };
                  char_device = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for character devices.";
                  };
                  socket = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for sockets.";
                  };
                  special = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for special files (not a file, directory, mount point, executable, pipe, socket, device or link).";
                  };
                  executable = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for executable files.";
                  };
                  mount_point = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for mount points.";
                  };
                };
              }
            );
            default = null;
            description = "Style for file kinds.";
          };

          perms = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  user_read = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the user-read permission bit.";
                  };
                  user_write = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the user-write permission bit.";
                  };
                  user_execute_file = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the user-execute permission bit of regular files.";
                  };
                  user_execute_other = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the user-execute permission bit of other file kinds.";
                  };
                  group_read = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the group-read permission bit.";
                  };
                  group_write = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the group-write permission bit.";
                  };
                  group_execute = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the group-execute permission bit.";
                  };
                  other_read = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the others-read permission bit.";
                  };
                  other_write = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the others-write permission bit.";
                  };
                  other_execute = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the others-execute permission bit.";
                  };
                  special_user_file = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for setuid, setgid and sticky permission bits of regular files.";
                  };
                  special_other = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for setuid, setgid and sticky permission bits of other file kinds.";
                  };
                  attribute = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the extended attribute indicator.";
                  };
                };
              }
            );
            default = null;
            description = "Style for permission bits.";
          };

          size = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  major = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a device's major ID.";
                  };
                  minor = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a device's minor ID.";
                  };
                  number_byte = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size number of files smaller than 1 KB/KiB.";
                  };
                  number_kilo = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size number of files between 1 KB/KiB and 1 MB/MiB.";
                  };
                  number_mega = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size number of files between 1 MB/MiB and 1 GB/GiB.";
                  };
                  number_giga = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size number of files between 1 GB/GiB and 1 TB/TiB.";
                  };
                  number_huge = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size number of files of 1 TB/TiB or more.";
                  };
                  unit_byte = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size unit of files smaller than 1 KB/KiB.";
                  };
                  unit_kilo = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size unit of files between 1 KB/KiB and 1 MB/MiB.";
                  };
                  unit_mega = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size unit of files between 1 MB/MiB and 1 GB/GiB.";
                  };
                  unit_giga = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size unit of files between 1 GB/GiB and 1 TB/TiB.";
                  };
                  unit_huge = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the size unit of files of 1 TB/TiB or more.";
                  };
                };
              }
            );
            default = null;
            description = "Style for file sizes.";
          };

          users = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  user_you = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a user that is you.";
                  };
                  user_root = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the root user.";
                  };
                  user_other = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a user that is someone else.";
                  };
                  group_yours = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a group you belong to.";
                  };
                  group_other = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a group you are not a member of.";
                  };
                  group_root = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a group related to root.";
                  };
                };
              }
            );
            default = null;
            description = "Style for user and group names.";
          };

          links = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  normal = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a number of hard links.";
                  };
                  multi_link_file = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the number of hard links of a regular file with at least two.";
                  };
                };
              }
            );
            default = null;
            description = "Style for hard links.";
          };

          git = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  new = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the new flag in Git.";
                  };
                  modified = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the modified flag in Git.";
                  };
                  deleted = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the deleted flag in Git.";
                  };
                  renamed = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the renamed flag in Git.";
                  };
                  typechange = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the modified-metadata (type change) flag in Git.";
                  };
                  ignored = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the ignored flag in Git.";
                  };
                  conflicted = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the conflicted flag in Git.";
                  };
                };
              }
            );
            default = null;
            description = "Style for git file status.";
          };

          git_repo = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  branch_main = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for the main branch of a repository.";
                  };
                  branch_other = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for any other branch of a repository.";
                  };
                  git_clean = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a clean repository.";
                  };
                  git_dirty = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for a dirty repository.";
                  };
                };
              }
            );
            default = null;
            description = "Style for git repository metadata.";
          };

          security_context = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  none = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for files without a security context.";
                  };
                  selinux = lib.mkOption {
                    type = lib.types.nullOr (
                      lib.types.submodule {
                        options = {
                          colon = lib.mkOption {
                            type = nullOrStyle;
                            default = null;
                            description = "Style for the colons separating SELinux context fields.";
                          };
                          user = lib.mkOption {
                            type = nullOrStyle;
                            default = null;
                            description = "Style for the SELinux user.";
                          };
                          role = lib.mkOption {
                            type = nullOrStyle;
                            default = null;
                            description = "Style for the SELinux role.";
                          };
                          typ = lib.mkOption {
                            type = nullOrStyle;
                            default = null;
                            description = "Style for the SELinux type.";
                          };
                          range = lib.mkOption {
                            type = nullOrStyle;
                            default = null;
                            description = "Style for the SELinux level.";
                          };
                        };
                      }
                    );
                    default = null;
                    description = "Style for SELinux security contexts.";
                  };
                };
              }
            );
            default = null;
            description = "Style for security context labels.";
          };

          file_type = lib.mkOption {
            type = lib.types.nullOr (
              lib.types.submodule {
                options = {
                  image = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for image files.";
                  };
                  video = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for video files.";
                  };
                  music = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for lossy music files.";
                  };
                  lossless = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for lossless music files.";
                  };
                  crypto = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for files related to cryptography (e.g. keys or certificates).";
                  };
                  document = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for document files (e.g. office suite documents or PDFs).";
                  };
                  compressed = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for compressed files.";
                  };
                  temp = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for temporary files (e.g. a text editor's backup file).";
                  };
                  compiled = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for compilation artifacts (e.g. Java class files).";
                  };
                  build = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for files used to build a project (e.g. Makefile).";
                  };
                  source = lib.mkOption {
                    type = nullOrStyle;
                    default = null;
                    description = "Style for source code files.";
                  };
                };
              }
            );
            default = null;
            description = "Style for file types.";
          };

          punctuation = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for punctuation characters.";
          };
          date = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for date and time values.";
          };
          inode = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for inode numbers.";
          };
          blocks = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for block counts.";
          };
          header = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for column headers.";
          };
          octal = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for octal permission values.";
          };
          flags = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for BSD flags.";
          };
          symlink_path = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for the path a symbolic link points to.";
          };
          control_char = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for non-printable control characters.";
          };
          broken_symlink = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for broken symbolic links.";
          };
          broken_path_overlay = lib.mkOption {
            type = nullOrStyle;
            default = null;
            description = "Style for the broken path overlay.";
          };

          filenames = lib.mkOption {
            type = lib.types.nullOr fileIconStyleSubmodule;
            default = null;
            description = "Style overrides keyed by file name.";
          };

          extensions = lib.mkOption {
            type = lib.types.nullOr fileIconStyleSubmodule;
            default = null;
            description = "Style overrides keyed by file extension.";
          };
        };
      };
      default = {};
      description = "eza theme, rendered as `theme.yml`.";
      apply = unit.lib.attrsets.removeNullOrEmptyAttrs;
    };
  });
}
