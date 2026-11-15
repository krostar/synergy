# Updating the golangci-lint schema

Three places must stay in sync:

| What                    | Path                                                           |
| ----------------------- | -------------------------------------------------------------- |
| Vendored CUE schema     | `dogfood/harmony/lib/nixago/files/golangci-lint/schema.cue`    |
| Nix collector (options) | `dogfood/harmony/collectors/data/ci/linters/golangci-lint.nix` |
| krostar config          | `dogfood/krostar/data/ci/linters/golangci-lint.nix`            |

## Steps

### 1. Fetch and import the upstream schema (in a scratch directory):

```sh
curl -sSfL https://golangci-lint.run/jsonschema/golangci.jsonschema.json > schema.json
cue import -f schema.json
diff -u <repo>/dogfood/harmony/lib/nixago/files/golangci-lint/schema.cue schema.cue
```

### 2. Review every hunk of the diff and list the functional changes:

added/removed/renamed linters, settings, options, enum values (gosec rules,
revive rules, govet analyzers, gocritic checks, ...), and type changes
(e.g. `string` -> `[...string]`). Comment-only changes need no collector update.

### 3. Copy the new `schema.cue` over the vendored one.

### 4. Mirror each functional change in the collector. Conventions:

- every option is `lib.mkOption { type = types.nullOr ...; default = null; description = ...; }`,
  except fields the schema marks as required, which use a non-null type and no default;
- CUE enums become `types.enum [ ... ]`, `[...T]` becomes `types.listOf T`;
- reuse the CUE comment as `description` (keep the existing text when upstream's is empty or worse);
- a CUE `[...{[string]: T}]` is `types.listOf (types.attrsOf T)`; a closed struct is a `types.submodule`;
- shared enums (linter names, gosec rules, revive rules, ...) are defined once
  in a `let` block — search for an existing value (e.g. `"G406"`) to find it.

### 5. Audit the collector against the upstream JSON schema (from the repository root):

```sh
python3 dogfood/harmony/lib/nixago/files/golangci-lint/audit.py <scratch>/schema.json
```

It evaluates the collector's option docs, which fails on invalid types
(`types.string`, `types.attrOf`, ...) and on options without a default, then
lists, by path: descriptions that differ, missing descriptions, and options
that exist only on one side (a wrong shape, such as a missing `attrsOf` level).
The "only in schema" section always lists list/map elements; those are expected.

### 6. Check the consumers for removed/renamed options:

```sh
grep -rnE '<removed-option>|<renamed-option>' dogfood --include='*.nix'
```

Also note new rules that get enabled automatically by `default = "all"`,
`enable-all-rules = true`, or `enable-all = true`: they may report new issues.

### 7. Validate:

```sh
# consumer configs vs. the new schema
nix eval --json --impure --expr 'let lib = (builtins.getFlake (toString ./.)).inputs.nixpkgs.lib; in
  builtins.removeAttrs (import ./dogfood/krostar/data/ci/linters/golangci-lint.nix {inherit lib;}) ["enable"]' > krostar.json
cue vet -c dogfood/harmony/lib/nixago/files/golangci-lint/schema.cue krostar.json

# collector type-checks and its output validates against the schema
nix eval --json --impure --expr '
  let lib = (builtins.getFlake (toString ./.)).inputs.nixpkgs.lib;
    rm = import ./dogfood/harmony/lib/attrsets/removeNullOrEmptyAttrs.nix {inherit lib;};
    col = import ./dogfood/harmony/collectors/data/ci/linters/golangci-lint.nix {
      systems = ["x"]; unit.lib.attrsets.removeNullOrEmptyAttrs = rm; };
    e = lib.evalModules { modules = [ col {
      config.data.x.ci.linters.golangci-lint = import ./dogfood/krostar/data/ci/linters/golangci-lint.nix {inherit lib;};
    } ]; };
  in builtins.removeAttrs e.config.data.x.ci.linters.golangci-lint ["enable"]' > full.json
cue vet -c dogfood/harmony/lib/nixago/files/golangci-lint/schema.cue full.json
```

Add the new options to the test module in that expression to exercise them.

### 8. Commit

## Prompt to reuse

> Update the nix configuration for golangci-lint: follow
> `dogfood/harmony/lib/nixago/files/golangci-lint/UPDATE.md`. Fetch the upstream
> JSON schema, `cue import` it, diff every attribute against the vendored
> `schema.cue`, replace it, mirror all functional changes in the harmony
> collector, run `audit.py` and fix every reported description or shape
> mismatch, then check krostar for anything that needs updating
> (removed/renamed options, newly auto-enabled rules). Validate with `cue vet`
> and the collector eval, and summarize the changes.
