{
  runCommand,
  python3,
  stickman-video-director-bundle,
}: let
  bundle = stickman-video-director-bundle;
in
  runCommand "stickman-video-director-skills-${bundle.version}" {
    pname = "stickman-video-director-skills";
    inherit (bundle) version;
    allowedReferences = [bundle];
    passthru.skillNames = ["directing-stickman-videos"];
    meta.description = "Explicit Pi skill and complete local reference bundle";
  } ''
    mkdir -p "$out/skills/directing-stickman-videos"
    cp ${bundle}/LICENSE "$out/LICENSE"
    ${python3}/bin/python3 ${./prepare-skill.py} ${bundle}/skill "$out"
  ''
