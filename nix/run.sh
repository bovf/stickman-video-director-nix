refuse() { printf '%s\n' "$*" >&2; exit 2; }
help() {
  printf '%s\n' \
    'stickman-video doctor [--style B4|B6|B8]' \
    'stickman-video --project DIR COMMAND [args]' \
    'stickman-video --project DIR script FILENAME.mjs|FILENAME.cjs|FILENAME.py [args]' \
    'Choose a dedicated writable project, never a home or system directory.' \
    'Runs offline; use paths relative to /project. Existing preview and approval gates apply.'
}

case "${1:---help}" in
  --help|-h|help) help; exit ;;
  --version|version) printf 'Stickman Video Director %s\n' "$STICKMAN_VERSION"; exit ;;
esac
umask 077
if [[ $1 == doctor ]]; then
  project=(--tmpfs /project)
else
  [[ $# -ge 3 && $1 == --project ]] || refuse 'Use --project DIR before the command.'
  root=$(realpath -e -- "$2") || refuse 'Project directory does not exist.'
  [[ -d "$root" ]] || refuse 'Select a directory.'
  home=$(realpath -m -- "${HOME:-/}")
  case "$root" in
    /|/home|/root|/tmp|/var|/run|/usr|/etc|/bin|/nix|/nix/*|/sys|/sys/*|/proc|/proc/*|/dev|/dev/*|/run/*|/etc/*|/usr/*|/var/lib/*)
      refuse 'Select a dedicated project directory, not a system directory.' ;;
    /home/*)
      [[ ${root#/home/} == */* ]] || refuse 'A home directory is not a project scope.' ;;
  esac
  [[ "$home/" != "$root/"* ]] || refuse 'A home directory or its parent is not a project scope.'
  # Don't expose host Unix sockets, pipes or devices through the project bind.
  special=$(find "$root" -xdev ! -type f ! -type d ! -type l -print -quit) ||
    refuse 'Could not verify the project tree.'
  [[ -z "$special" ]] || refuse 'Project contains special files; use a clean copy.'
  project=(--bind "$root" /project)
  shift 2
fi

if [[ $1 == script ]]; then
  [[ $# -ge 2 && $2 =~ ^[[:alnum:]_][[:alnum:]_.-]*\.(mjs|cjs|py)$ ]] ||
    refuse 'Select a shipped helper by filename.'
  [[ -f "$STICKMAN_SKILL/scripts/$2" ]] || refuse 'Unknown shipped helper.'
  helper="/stickman/scripts/$2"
  if [[ $2 == *.py ]]; then program="$STICKMAN_PYTHON"; else program="$STICKMAN_NODE"; fi
  shift 2
else
  program="$STICKMAN_NODE"
  helper="/stickman/scripts/autopilot.mjs"
fi
exec bwrap --unshare-all --die-with-parent --new-session --clearenv \
  --ro-bind /nix/store /nix/store --proc /proc --dev /dev --tmpfs /tmp \
  --ro-bind "$STICKMAN_SKILL" /stickman --ro-bind "$STICKMAN_MODULES" /stickman/node_modules \
  --dir /tmp/home --dir /tmp/config --dir /tmp/cache --dir /tmp/data --dir /tmp/run \
  --dir /bin --ro-bind "$STICKMAN_BASH" /bin/sh \
  --dir /usr --dir /usr/bin --ro-bind "$STICKMAN_ENV" /usr/bin/env \
  --setenv HOME /tmp/home --setenv XDG_CONFIG_HOME /tmp/config \
  --setenv XDG_CACHE_HOME /tmp/cache --setenv XDG_DATA_HOME /tmp/data \
  --setenv XDG_RUNTIME_DIR /tmp/run --setenv PATH "$STICKMAN_TOOLS" \
  --setenv B6_PYTHON "$STICKMAN_PYTHON" --setenv B8_PYTHON "$STICKMAN_PYTHON" \
  --setenv PYTHONDONTWRITEBYTECODE 1 \
  "${project[@]}" --remount-ro / --chdir /project -- "$program" "$helper" "$@"
