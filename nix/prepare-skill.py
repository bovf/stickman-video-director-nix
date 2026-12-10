import json
import sys
from pathlib import Path

source, package = map(Path, sys.argv[1:])
entry = Path("skills/directing-stickman-videos/SKILL.md")
out = (package / entry).parent
first, header, body = (source / "SKILL.md").read_text().split("---\n", 2)
assert not first.strip() and "name: directing-stickman-videos\n" in header
assert "disable-model-invocation" not in header
note = """**Nix / Pi — full local bundle.** The reference media, scripts and templates
are already installed as read-only resources. Do not run any upstream setup,
pip/npm installers, browser login, or updater. Use `stickman-video doctor` for
a dependency check. Run the Code Engine with `stickman-video --project DIR COMMAND`
inside a dedicated, approved working copy; other shipped helpers can run with
`stickman-video --project DIR script FILENAME ...`. Inside the wrapper, paths
are relative to `/project`. The wrapper has no network, personal configuration,
or provider keys. A-mode planning is available; cloud calls, voice spend, media
sharing and publishing are separate operator decisions. Upstream preview/approval
gates still apply; never fabricate human sign-off. Reference clips are for
comparison, not license to republish them or substitute them for new scenes.

"""
(out / "SKILL.md").write_text("---\n" + header + "disable-model-invocation: true\n---\n\n" + note + body.lstrip())
for name in ("assets", "references", "scripts", "examples", "package.json", "package-lock.json"):
    (out / name).symlink_to(source / name)
(package / "package.json").write_text(json.dumps({
    "name": "stickman-video-director-skills",
    "pi": {"skills": ["./" + entry.as_posix()]},
}, indent=2) + "\n")
