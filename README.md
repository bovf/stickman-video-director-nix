# stickman-video-director-nix

Declarative Nix packaging for Stickman Video Director (`v2026.12.10.1`, revision `621bc0dad3dfa413e20acd1d2502cd9a292f2b1b`).

The upstream release ZIP and manifest are hash-pinned in `nix/pin.json`. The build verifies all 2,501 file digests and rejects unexpected files, symlinks, or unsafe paths. No archive or media is stored in this Git repository; the unpacked release is about 735 MiB.

## Outputs

| Output | Purpose |
| --- | --- |
| `.#bundle` | Full unpacked upstream release with audio, font, and reference notices. Marked local-only so binary caches do not redistribute mixed-license assets. |
| `.#skills` | Explicit-invocation Pi skill `/skill:directing-stickman-videos`. References the bundle for relative assets without pulling Node/Python renderers, extensions, or MCP servers. |
| `.#runtime` (default) | `x86_64-linux` offline CLI `stickman-video` with locked npm `canvas`/`sharp`, FFmpeg/FFprobe, and Python (Pillow, NumPy, SciPy, OpenCV). |

## Local CLI

```sh
nix run . -- doctor
nix run . -- --project "$PWD/working-copy" init draft --style B1
nix run . -- --project "$PWD/working-copy" workflow --style B3 --ratio 16:9
```

Point `--project` at a dedicated working copy. The wrapper maps it to `/project` inside an offline sandbox with private temporary HOME/XDG directories, no inherited API keys, no GUI sockets, and read-only `/nix/store` access. Because `/project` is writable, keep credentials out of it. `script <filename>` only executes shipped helper scripts.

The release tree and locked npm dependencies are mounted read-only together inside the wrapper, avoiding a second 735 MiB copy while keeping relative reference checks working. Sharp and libvips binaries keep their original ELF metadata so native bindings do not crash.

Local Code Engine workflows run offline with authored scenes, supplied audio, and upstream preview/approval checks intact. Model Engine storyboards can be planned locally, but cloud video and TTS providers are not wired in. Review the media notices inside the bundle before publishing rendered videos.

## Import into another flake

Pin `github:bovf/stickman-video-director-nix/main` with `inputs.nixpkgs.follows = "nixpkgs"` and apply `overlays.default`.

In Home Manager, import `homeManagerModules.default` and set `programs.stickman-video-director.enable = true` if you want the offline `stickman-video` CLI (off by default). Add `pkgs.stickman-video-director-skills` to your Pi package list separately. This flake does not write Pi settings or start background processes.

## Checking and updating

```sh
nix flake check --no-write-lock-file --builders '' -L
nix flake check --no-write-lock-file --all-systems --no-build
```

Checks verify the 2,501-file manifest, doctors for B1/B4/B6/B8, a synthetic B1 audio/video preview, B9 stroke scheduling, and scope/approval refusals. `tests/pi-discovery.mjs` tests isolated Pi skill discovery when supplied a Pi package. Data outputs evaluate on all advertised systems; the native runtime targets `x86_64-linux`.

To update upstream, resolve the new release tag to a commit SHA, verify the archive/manifest digests and code license, update the bounds and npm hash in `nix/pin.json`, and re-run `nix flake check`. Update `nixpkgs` separately.

## Mirrors

Private GitLab (`git@gitlab.dobryops.com:nix/stickman-video-director-nix.git`) is canonical. Protected `main` pushes mirror Nix source files only to `https://github.com/bovf/stickman-video-director-nix` and `https://codeberg.org/bovfbovf/stickman-video-director-nix` via `.gitlab-ci.yml`. CI does not build packages, cache binaries, or commit upstream media archives.
