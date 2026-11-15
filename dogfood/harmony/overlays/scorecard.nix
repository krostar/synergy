# nixpkgs ships scorecard 5.5.0 with a stale darwin vendorHash, failing its go-modules fixed-output derivation.
# The override only applies to that exact broken hash, so it is a no-op on linux and once nixpkgs is fixed.
_: _: prev: {
  scorecard =
    if prev.scorecard.vendorHash == "sha256-y9URHMmKm4JnTHb7RkrL5LaCrcp6b7DOMwNnVrO1rvo="
    then prev.scorecard.overrideAttrs (_: {vendorHash = "sha256-0KKKZheDNRPLBWtwXgXXG+ixpESO+Gq1FsW83PldiVo=";})
    else prev.scorecard;
}
