# Stickman Video Director for Nix

Private, declarative packaging of **v2026.12.10.1** at upstream revision `621bc0dad3dfa413e20acd1d2502cd9a292f2b1b`. The official ZIP and its manifest are independently hash-pinned. The build validates all 2,501 file digests and rejects extra files, symlinks, special files and unsafe paths. The expanded upstream tree is about 735 MiB. No archive or media is committed to this repo.

| Export | What it provides |
| --- | --- |
| `.#bundle` | Full official release with its audio, font and reference notices. Data only, marked local-only for the Badwater cache policy; the mixed-license asset bundle is not offered for binary redistribution. |
| `.#skills` | The explicit-only Pi skill `/skill:directing-stickman-videos`. Uses the complete bundle for relative reference paths, but needs no renderer or installed Node/Python runtime. No node extension, installer, registration hook or MCP. |
| `.#runtime` / `.#default` | The x86_64 Linux CLI `stickman-video`, with the locked npm canvas and sharp modules, FFmpeg/FFprobe and managed Python with Pillow, NumPy, SciPy and OpenCV. |

## Local use

```sh
nix run . -- doctor
nix run . -- --project "$PWD/working-copy" init draft --style B1
nix run . -- --project "$PWD/working-copy" workflow --style B3 --ratio 16:9
```

Create or choose the working copy yourself. The wrapper maps it to `/project`; use paths relative to that directory. It operates offline with private temporary HOME/XDG directories, no inherited API keys, no GUI sockets, and read-only access to `/nix/store`. The selected project is writable, so use a separate copy and keep credentials out of it. Scripts launched under `script <filename>` must be shipped helpers. This is not permission to run arbitrary third-party scenes or give real project content to a model.

The release and its locked npm dependencies are mounted together read-only in the wrapper. This keeps upstream's real-file reference checks intact without duplicating 735 MiB of assets. The locked Sharp/libvips binaries keep their original ELF metadata; rewriting it crashes this build.

The full upstream content is available, not every route automatically executable. Use authored scenes, supplied audio and approved reference media for local Code Engine work. The native CLI retains the upstream preview/review/approval checks; do not generate fake approval receipts. Model Engine storyboards can be planned without accounts, but cloud generation and TTS are **not** connected. Copy approved provider outputs into a project if authorized separately. Media credits are inside the bundle; check the terms of each asset before publishing a video.

## In another flake

Add the approved private Git input with `inputs.nixpkgs.follows = "nixpkgs"` and use `overlays.default`. In Home Manager, import `homeManagerModules.default` and explicitly select `programs.stickman-video-director.enable = true` only if you want the offline CLI. This option is default-off. Add `pkgs.stickman-video-director-skills` separately to your existing Pi resource package list. This flake does not own any agent settings or start processes on activation.

## Verification and release maintenance

`nix flake check --no-write-lock-file --builders '' -L` validates the release and the native offline runtime. The runtime smoke checks doctors for B1/B4/B6/B8, a synthetic tone and short B1 audio/video preview, B9 scheduling, and scope and approval refusals. It is not acceptance of every style, voice, or finished production. `tests/pi-discovery.mjs` takes the caller's Pi package and this flake's skill output in a disposable offline home. The data exports are available for the other advertised flake systems; the native runtime is only accepted on x86_64 Linux.

For an upstream update, resolve the stable release tag to its immutable Git revision, check both official release digests and the standalone code license, update the exact file count/expanded-byte bounds and npm dependency hash in `nix/pin.json`, then rerun the gates before promotion. Update nixpkgs separately.

## GitLab CI source mirrors

The private GitLab `origin` is canonical. On protected default-branch pushes,
[GitLab CI](.gitlab-ci.yml) mirrors source only to
`https://github.com/bovf/stickman-video-director-nix` and
`https://codeberg.org/bovfbovf/stickman-video-director-nix` on the `nix-cache`
runner, matching `pi-nix` and `artcraft-nix`. Configure protected, masked
`GITHUB_TOKEN` and `CODEBERG_TOKEN` (or explicit `GITHUB_MIRROR_URL` /
`CODEBERG_MIRROR_URL`) CI variables on the GitLab project.

CI does **not** build packages, upload binaries/caches, commit or mirror the
upstream media archive, push feature branches/tags, or modify consuming repos.
The release bundle remains marked local-only for binary caches. Verify both
public mirror heads and source NARs before switching consumer inputs; do not
treat a skipped mirror as success.
