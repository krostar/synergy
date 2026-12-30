{
  lib,
  pkgs,
  ...
}:
pkgs.buildGo127Module rec {
  pname = "gta";
  version = "0.3.0";

  src = pkgs.fetchFromGitHub {
    owner = "digitalocean";
    repo = "gta";
    tag = "v${version}";
    hash = "sha256-zh31/ccK6P43pwcU+2kFkXxO6Ws0mCRFy4/upQ13gvQ=";
  };

  subPackages = ["cmd/gta"];
  vendorHash = null;

  patches = [./load-current-module-only.patch];

  nativeBuildInputs = [pkgs.makeWrapper];

  postInstall = ''
    wrapProgram $out/bin/gta --suffix PATH : ${lib.makeBinPath [pkgs.git]}
  '';

  meta = {
    description = "Detect which go packages are affected by a set of changes, including dependents";
    homepage = "https://github.com/digitalocean/gta";
    license = lib.licenses.asl20;
    mainProgram = "gta";
  };
}
