{ systems, unit, ... }: { lib, ... }: {
  options.data = lib.attrsets.genAttrs systems (_: {
    dev.sops = {
      enable = lib.mkEnableOption "sops";
      settings = lib.mkOption {
        type = lib.types.submodule {
          options =
            let
              keysType = lib.types.either lib.types.str (lib.types.listOf lib.types.str);

              keyGroupType = lib.types.submodule {
                options = {
                  age = lib.mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [ ];
                    description = "Age keys.";
                  };

                  azure_keyvault = lib.mkOption {
                    type = lib.types.listOf (
                      lib.types.submodule {
                        options = {
                          key = lib.mkOption {
                            type = lib.types.str;
                            description = "Azure Key Vault key name.";
                          };

                          vaultUrl = lib.mkOption {
                            type = lib.types.str;
                            description = "Azure Key Vault URL.";
                          };

                          version = lib.mkOption {
                            type = lib.types.nullOr lib.types.str;
                            default = null;
                            description = "Key version; the latest version is used when unset.";
                          };
                        };
                      }
                    );
                    default = [ ];
                    description = "Azure Key Vault keys.";
                  };

                  gcp_kms = lib.mkOption {
                    type = lib.types.listOf (
                      lib.types.submodule {
                        options = {
                          resource_id = lib.mkOption {
                            type = lib.types.str;
                            description = "GCP KMS resource ID.";
                          };
                        };
                      }
                    );
                    default = [ ];
                    description = "GCP KMS keys.";
                  };

                  hc_vault = lib.mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [ ];
                    description = "HashiCorp Vault keys.";
                  };

                  hckms = lib.mkOption {
                    type = lib.types.listOf (
                      lib.types.submodule {
                        options = {
                          key_id = lib.mkOption {
                            type = lib.types.str;
                            description = "HuaweiCloud KMS key ID, formatted as region:key-uuid.";
                          };
                        };
                      }
                    );
                    default = [ ];
                    description = "HuaweiCloud KMS keys.";
                  };

                  kms = lib.mkOption {
                    type = lib.types.listOf (
                      lib.types.submodule {
                        options = {
                          aws_profile = lib.mkOption {
                            type = lib.types.nullOr lib.types.str;
                            default = null;
                            description = "AWS profile used to access the key.";
                          };

                          arn = lib.mkOption {
                            type = lib.types.str;
                            description = "KMS key ARN.";
                          };

                          context = lib.mkOption {
                            type = lib.types.attrsOf (lib.types.nullOr lib.types.str);
                            default = { };
                            description = "Encryption context.";
                          };

                          role = lib.mkOption {
                            type = lib.types.nullOr lib.types.str;
                            default = null;
                            description = "IAM role to assume.";
                          };
                        };
                      }
                    );
                    default = [ ];
                    description = "AWS KMS keys.";
                  };

                  merge = lib.mkOption {
                    type = lib.types.listOf keyGroupType;
                    default = [ ];
                    description = "Key groups whose keys are merged into this key group (same structure as key_groups items).";
                  };

                  pgp = lib.mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [ ];
                    description = "PGP keys.";
                  };
                };
              };

              creationRuleOptions = {
                age = lib.mkOption {
                  type = lib.types.nullOr keysType;
                  default = null;
                  description = "Age recipients, as a comma-separated string or a list of strings.";
                };

                aws_profile = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "AWS profile to use.";
                };

                azure_keyvault = lib.mkOption {
                  type = lib.types.nullOr keysType;
                  default = null;
                  description = "Azure Key Vault key URLs, as a comma-separated string or a list of strings.";
                };

                encrypted_comment_regex = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Regex for encrypted comments.";
                };

                encrypted_regex = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Regex for encrypted content.";
                };

                encrypted_suffix = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Suffix for encrypted files.";
                };

                gcp_kms = lib.mkOption {
                  type = lib.types.nullOr keysType;
                  default = null;
                  description = "GCP KMS resource IDs, as a comma-separated string or a list of strings.";
                };

                hc_vault_transit_uri = lib.mkOption {
                  type = lib.types.nullOr keysType;
                  default = null;
                  description = "HashiCorp Vault transit key URIs, as a comma-separated string or a list of strings.";
                };

                hckms = lib.mkOption {
                  type = lib.types.nullOr (lib.types.listOf lib.types.str);
                  default = null;
                  description = "HuaweiCloud KMS key IDs, each formatted as region:key-uuid.";
                };

                key_groups = lib.mkOption {
                  type = lib.types.listOf keyGroupType;
                  default = [ ];
                  description = "Key groups for this creation rule; when set, the rule-level key options (age, pgp, kms, ...) are ignored.";
                };

                kms = lib.mkOption {
                  type = lib.types.nullOr keysType;
                  default = null;
                  description = "AWS KMS key ARNs, as a comma-separated string or a list of strings.";
                };

                mac_only_encrypted = lib.mkOption {
                  type = lib.types.nullOr lib.types.bool;
                  default = null;
                  description = "Compute the MAC only over values which end up encrypted.";
                };

                path_regex = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Path regex for this rule.";
                };

                pgp = lib.mkOption {
                  type = lib.types.nullOr keysType;
                  default = null;
                  description = "PGP key fingerprints, as a comma-separated string or a list of strings.";
                };

                shamir_threshold = lib.mkOption {
                  type = lib.types.nullOr lib.types.int;
                  default = null;
                  description = "Shamir secret sharing threshold.";
                };

                unencrypted_comment_regex = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Regex for unencrypted comments.";
                };

                unencrypted_regex = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Regex for unencrypted content.";
                };

                unencrypted_suffix = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Suffix for unencrypted files.";
                };
              };
            in
            {
              creation_rules = lib.mkOption {
                type = lib.types.listOf (lib.types.submodule { options = creationRuleOptions; });
                default = [ ];
                description = "SOPS creation rules.";
              };

              destination_rules = lib.mkOption {
                type = lib.types.listOf (
                  lib.types.submodule {
                    options = {
                      gcs_bucket = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                        description = "GCS bucket for destination.";
                      };

                      gcs_prefix = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                        description = "GCS prefix for destination.";
                      };

                      omit_extensions = lib.mkOption {
                        type = lib.types.nullOr lib.types.bool;
                        default = null;
                        description = "Whether to omit file extensions.";
                      };

                      path_regex = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                        description = "Path regex for this destination rule.";
                      };

                      recreation_rule = lib.mkOption {
                        type = lib.types.nullOr (lib.types.submodule { options = creationRuleOptions; });
                        default = null;
                        description = "Recreation rule (same structure as creation_rules items).";
                      };

                      s3_bucket = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                        description = "S3 bucket for destination.";
                      };

                      s3_prefix = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                        description = "S3 prefix for destination.";
                      };

                      vault_address = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                        description = "Vault address.";
                      };

                      vault_kv_mount_name = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                        description = "Vault KV mount name.";
                      };

                      vault_kv_version = lib.mkOption {
                        type = lib.types.nullOr lib.types.int;
                        default = null;
                        description = "Vault KV version.";
                      };

                      vault_path = lib.mkOption {
                        type = lib.types.nullOr lib.types.str;
                        default = null;
                        description = "Vault path.";
                      };
                    };
                  }
                );
                default = [ ];
                description = "SOPS destination rules.";
              };

              stores = lib.mkOption {
                type = lib.types.submodule {
                  options = {
                    dotenv = lib.mkOption {
                      type = lib.types.nullOr lib.types.attrs;
                      default = null;
                      description = "Dotenv store configuration.";
                    };

                    ini = lib.mkOption {
                      type = lib.types.nullOr lib.types.attrs;
                      default = null;
                      description = "INI store configuration.";
                    };

                    json_binary = lib.mkOption {
                      type = lib.types.nullOr (
                        lib.types.submodule {
                          options = {
                            indent = lib.mkOption {
                              type = lib.types.int;
                              description = "JSON binary indentation.";
                            };
                          };
                        }
                      );
                      default = null;
                      description = "JSON binary store configuration.";
                    };

                    json = lib.mkOption {
                      type = lib.types.nullOr (
                        lib.types.submodule {
                          options = {
                            indent = lib.mkOption {
                              type = lib.types.int;
                              description = "JSON indentation.";
                            };
                          };
                        }
                      );
                      default = null;
                      description = "JSON store configuration.";
                    };

                    yaml = lib.mkOption {
                      type = lib.types.nullOr (
                        lib.types.submodule {
                          options = {
                            indent = lib.mkOption {
                              type = lib.types.int;
                              description = "YAML indentation.";
                            };
                          };
                        }
                      );
                      default = null;
                      description = "YAML store configuration.";
                    };
                  };
                };
                default = { };
                description = "SOPS stores configuration.";
              };
            };
        };
        apply = unit.lib.attrsets.removeNullOrEmptyAttrs;
        default = { };
        description = "SOPS configuration.";
      };
    };
  });
}
