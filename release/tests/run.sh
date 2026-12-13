#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
work=$(mktemp -d "${TMPDIR:-/tmp}/aztec-p8.XXXXXXXX")
echo "$work"
cp "${1:-release/build/aztec_ensoniq.po}" "$work/test.po"
cp release/tests/play.lua "$work"
cd "$work"
export SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy
run_game() {
  export SCENARIO="$1"
  "${MAME:-mame}" apple2gs -rompath "${MAME_ROMS:-$HOME/Library/Application Support/Ample/roms}" \
    -sl7 cffa2 -hard1 "$PWD/test.po" -ramsize 4M -window -nomaximize -resolution 640x480 \
    -skip_gameinfo -video none -sound none -nothrottle -seconds_to_run "$2" \
    -autoboot_delay 0 -autoboot_script "$PWD/play.lua" -wavwrite "$PWD/$1.wav"
}
run_game start 100
run_game resume 78
run_game credits 127
for test in start resume credits; do test -s "$test.ok"; done
cadius CHECKVOLUME test.po
python3 - <<'PY'
from array import array
import wave

def sample(wav, start, seconds):
    rate = wav.getframerate()
    wav.setpos(start*rate)
    data = wav.readframes(seconds*rate)
    assert len(data) == seconds*rate*wav.getnchannels()*wav.getsampwidth()
    return array('h',data)

with wave.open('start.wav','rb') as wav:
    assert wav.getsampwidth()==2
    for t in (52,68,77,86):
        s = sample(wav,t,2)
        assert any(s), f'No audio at {t}s'
    if wav.getnchannels()==9:  # MAME records speaker then eight DOC outputs
        s=sample(wav,68,2)
        assert any(s[1::9]) and any(s[2::9]) and s[1::9]!=s[2::9]
    assert not any(sample(wav,98,1)), 'Audio still active after Quit'
with wave.open('credits.wav','rb') as wav:
    assert any(sample(wav,62,2)), 'No credits music'
print('PASS: 8-bit gameplay, audio, save, cold resume, credits and relaunch')
PY
