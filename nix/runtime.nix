{
  lib,
  runCommand,
  buildNpmPackage,
  writeShellApplication,
  nodejs_22,
  python3,
  ffmpeg,
  bubblewrap,
  bash,
  coreutils,
  findutils,
  stickman-video-director-bundle,
}: let
  bundle = stickman-video-director-bundle;
  pin = builtins.fromJSON (builtins.readFile ./pin.json);
  node = nodejs_22;
  pythonEnv = python3.withPackages (ps: with ps; [pillow numpy scipy opencv4]);
  src = runCommand "stickman-runtime-source-${pin.version}" {} ''
    mkdir "$out"
    cp ${bundle}/skill/{package.json,package-lock.json} "$out/"
  '';
  payload = buildNpmPackage {
    pname = "stickman-runtime-payload";
    inherit (pin) version npmDepsHash;
    inherit src;
    nodejs = node;
    dontNpmBuild = true;
    npmFlags = ["--ignore-scripts" "--omit=dev"];
    npmInstallFlags = ["--ignore-scripts" "--omit=dev"];
    # The locked Sharp/libvips distribution loads with its own relative ELF
    # paths. Rewriting them with autoPatchelf crashes it on this Node build.
    dontPatchELF = true;
    dontStrip = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -r node_modules "$out/"
      runHook postInstall
    '';
  };
  tools = [node pythonEnv ffmpeg bash coreutils];
in
  writeShellApplication {
    name = "stickman-video";
    inheritPath = false;
    runtimeInputs = [bubblewrap coreutils findutils];
    runtimeEnv = {
      STICKMAN_SKILL = "${bundle}/skill";
      STICKMAN_MODULES = "${payload}/node_modules";
      STICKMAN_TOOLS = lib.makeBinPath tools;
      STICKMAN_NODE = "${node}/bin/node";
      STICKMAN_PYTHON = "${pythonEnv}/bin/python3";
      STICKMAN_BASH = "${bash}/bin/bash";
      STICKMAN_ENV = "${coreutils}/bin/env";
      STICKMAN_VERSION = pin.version;
    };
    passthru = {inherit bundle payload pythonEnv;};
    text = builtins.readFile ./run.sh;
    meta = {
      description = "Stickman local video runtime for a dedicated writable project";
      mainProgram = "stickman-video";
      platforms = ["x86_64-linux"];
      license = lib.licenses.mit;
    };
  }
