{pkgs}: let
  cli = pkgs.stickman-video-director;
in {
  runtime = pkgs.runCommand "stickman-offline-runtime-tests" {} ''
    export PATH="${pkgs.lib.makeBinPath [cli pkgs.ffmpeg pkgs.jq]}:$PATH"
    # A runner may use /nix/var/nix/builds as TMPDIR; it is correctly rejected by
    # the production scope guard. Use dedicated private /tmp directories.
    fixture=$(mktemp -d /tmp/stickman-fixture.XXXXXXXX)
    outside=$(mktemp -d /tmp/stickman-outside.XXXXXXXX)
    trap 'rm -rf -- "$fixture" "$outside"' EXIT
    export HOME="$outside"
    export GEMINI_API_KEY=synthetic-not-an-account
    for style in B1 B4 B6 B8; do
      stickman-video doctor --style "$style" > "$TMPDIR/doctor-$style.json"
    done
    jq -e '.network_checked == false and .gemini_key_present == false and (.checks|all(.[]; . == true))' "$TMPDIR/doctor-B1.json" >/dev/null
    if stickman-video --project "$HOME" workflow; then
      echo 'Refused HOME scope unexpectedly accepted' >&2
      exit 1
    fi
    ffmpeg -nostdin -v error -f lavfi -i sine=frequency=310:duration=0.85 "$fixture/voice.wav"
    cp "$fixture/voice.wav" "$outside/private.wav"
    if stickman-video --project "$fixture" probe "$outside/private.wav"; then
      echo 'Outside read succeeded' >&2
      exit 1
    fi
    mkfifo "$fixture/refused.fifo"
    if stickman-video --project "$fixture" workflow; then
      echo 'Project special file unexpectedly exposed' >&2
      exit 1
    fi
    rm -- "$fixture/refused.fifo"
    cp ${./preview.json} "$fixture/project.json"
    if stickman-video --project "$fixture" render project.json >"$TMPDIR/without-approval.out" 2>"$TMPDIR/without-approval.err"; then
      echo 'Final render skipped user approval' >&2
      exit 1
    fi
    grep -F 'user-approved preview' "$TMPDIR/without-approval.err"
    stickman-video --project "$fixture" preview project.json --seconds 0.85 > "$TMPDIR/preview.json"
    test -s "$fixture/output/preview.mp4"
    ffprobe -v error -show_streams -of json "$fixture/output/preview.mp4" > "$TMPDIR/probe.json"
    jq -e 'any(.streams[]; .codec_type=="audio") and any(.streams[]; .codec_type=="video" and .width==640 and .height==360 and .codec_name=="h264")' "$TMPDIR/probe.json" >/dev/null
    test -s "$fixture/output/preview.srt"
    printf '%s\n' '[{"scene":"fixture","gid":"one","start":0,"end":0.2},{"scene":"fixture","gid":"two","start":0.2,"end":0.4}]' > "$fixture/strokes.json"
    stickman-video --project "$fixture" script b9_check_stroke_schedule.py strokes.json > "$TMPDIR/strokes.json"
    jq -e '.status == "pass" and .peak_simultaneous_writing == 1' "$TMPDIR/strokes.json" >/dev/null
    echo 'PASS actual offline audio/video preview, B9 schedule, scope and approval refusals'
    touch "$out"
  '';
}
