#!/usr/bin/env python3
"""Compare the golangci-lint collector options against the upstream JSON schema.

Usage (from the repository root):
    python3 dogfood/harmony/lib/nixago/files/golangci-lint/audit.py schema.json

Reports, by option path:
  - descriptions that differ from the schema;
  - options without a description while the schema has one;
  - options that exist only in the collector or only in the schema (shape mismatches).

Evaluating the collector also generates its option docs, which catches invalid
types (e.g. `types.string`) and options declared without a default.
"""

import json
import re
import subprocess
import sys

COLLECTOR = "dogfood/harmony/collectors/data/ci/linters/golangci-lint.nix"
PREFIX = "data.x.ci.linters.golangci-lint."

NIX_EXPR = f"""
let
  lib = (builtins.getFlake (toString ./.)).inputs.nixpkgs.lib;
  rm = import ./dogfood/harmony/lib/attrsets/removeNullOrEmptyAttrs.nix {{ inherit lib; }};
  col = import ./{COLLECTOR} {{
    systems = [ "x" ];
    unit.lib.attrsets.removeNullOrEmptyAttrs = rm;
  }};
  e = lib.evalModules {{ modules = [ col ]; }};
in
map (o: {{ inherit (o) name; description = o.description or null; }}) (lib.optionAttrSetToDocList e.options)
"""


def schema_descriptions(schema):
    def resolve(node):
        for _ in range(20):
            if not (isinstance(node, dict) and "$ref" in node):
                break
            target = schema
            for key in node["$ref"].lstrip("#/").split("/"):
                target = target[key]
            node = {**target, **{k: v for k, v in node.items() if k != "$ref"}}
        return node

    out = {}

    def walk(node, path, depth=0):
        if depth > 40:
            return
        node = resolve(node)
        if not isinstance(node, dict):
            return
        if path:
            out.setdefault(path, set())
            if node.get("description"):
                out[path].add(node["description"])
        for key, sub in node.get("properties", {}).items():
            walk(sub, path + (key,), depth + 1)
        if isinstance(node.get("items"), dict):
            walk(node["items"], path + ("*",), depth + 1)
        if isinstance(node.get("additionalProperties"), dict):
            walk(node["additionalProperties"], path + ("<name>",), depth + 1)
        for sub in node.get("patternProperties", {}).values():
            walk(sub, path + ("<name>",), depth + 1)
        for combinator in ("anyOf", "oneOf", "allOf"):
            for sub in node.get(combinator, []):
                walk(sub, path, depth + 1)
        for branch in ("then", "else"):
            if branch in node:
                walk(node[branch], path, depth + 1)

    walk(schema, ())
    return out


def nix_descriptions():
    raw = subprocess.run(
        ["nix", "eval", "--json", "--impure", "--expr", NIX_EXPR],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    out = {}
    for opt in json.loads(raw):
        name = opt["name"]
        if not name.startswith(PREFIX) or "_module" in name:
            continue
        desc = opt["description"]
        if isinstance(desc, dict):
            desc = desc.get("text")
        out[tuple(name[len(PREFIX) :].split("."))] = desc
    out.pop(("enable",), None)
    return out


def main():
    with open(sys.argv[1]) as f:
        schema = schema_descriptions(json.load(f))
    nix = nix_descriptions()

    def norm(text):
        return re.sub(r"[^a-z0-9]", "", (text or "").lower())

    differ, missing, nix_only = [], [], []
    for path, desc in sorted(nix.items()):
        if path not in schema:
            nix_only.append(path)
        elif schema[path] and desc is None:
            missing.append((path, schema[path]))
        elif schema[path] and not any(norm(desc) == norm(s) for s in schema[path]):
            differ.append((path, desc, schema[path]))
    schema_only = sorted(p for p, d in schema.items() if d and p not in nix)

    fmt = ".".join
    print(f"## DESCRIPTION DIFFERS ({len(differ)})")
    for path, desc, expected in differ:
        print(f"{fmt(path)}\n  nix:    {desc}\n  schema: {' | '.join(expected)}")
    print(f"\n## MISSING DESCRIPTION ({len(missing)})")
    for path, expected in missing:
        print(f"{fmt(path)}\n  schema: {' | '.join(expected)}")
    print(f"\n## ONLY IN COLLECTOR ({len(nix_only)})")
    for path in nix_only:
        print(fmt(path))
    print(f"\n## ONLY IN SCHEMA, list/map elements are expected here ({len(schema_only)})")
    for path in schema_only:
        print(fmt(path))


if __name__ == "__main__":
    main()
