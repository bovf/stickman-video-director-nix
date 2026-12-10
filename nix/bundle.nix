{
  runCommand,
  fetchurl,
  python3,
  lib,
}: let
  pin = builtins.fromJSON (builtins.readFile ./pin.json);
  repo = "https://github.com/kaomei/stickman-video-director";
  release = "${repo}/releases/download/v${pin.version}";
  fixed = file:
    fetchurl {
      inherit (file) name hash;
      url = "${release}/${file.name}";
    };
  license = fetchurl {
    name = "LICENSE";
    url = "https://raw.githubusercontent.com/kaomei/stickman-video-director/${pin.revision}/LICENSE";
    hash = pin.licenseHash;
  };
in
  runCommand "stickman-video-director-bundle-${pin.version}" {
    pname = "stickman-video-director-bundle";
    inherit (pin) version;
    allowedReferences = [];
    meta.description = "Exact Stickman release with mixed-license reference media (local-only)";
    passthru.sourceRev = pin.revision;
  } ''
      mkdir -p "$out/skill" "$out/nix-support"
      ${python3}/bin/python3 ${./unpack.py} ${fixed pin.archive} ${fixed pin.manifest} ${./pin.json} "$out/skill"
      # Empty mount point for the separate npm payload. No dependencies in the bundle.
    mkdir "$out/skill/node_modules"
    cp ${license} "$out/LICENSE"
      cp ${fixed pin.manifest} "$out/skill-manifest.json"
      touch "$out/nix-support/badwater-local-only"
  ''
