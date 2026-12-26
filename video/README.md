# The launch film

A film about Redcell, written in Blood with [Bloodshot](https://github.com/anomalyco/bloodshot).
The picture and the sound both come from `redcell.blood`; nothing is edited by hand afterwards.

**Being remade.** `redcell.blood` now holds the first 17 seconds of the third cut. The whole second cut is in the history
(commit "End the film on the new logo"), and its later scenes come back in the new style once this part is approved.

```sh
git clone https://github.com/anomalyco/bloodshot && (cd bloodshot && ./scripts/bloodshot setup)
export BLOODSHOT=$PWD/bloodshot
video/run.sh verify          # layout and motion checks, seconds
video/render.sh redcell.mp4  # the whole film, 1920x1080 at 60 frames a second
```

| File | What it holds |
|---|---|
| `redcell.blood` | The scenes and the sound, on one clock |
| `cell/` | A small program that draws the tumbling cell: `blood run --release cell.main -- 384 ../assets/cell` |
| `ink.blood` | The smoke behind them, drawn once and reused |
| `app_shots.blood` | A stand-in for `app/main.blood` that draws the real window in the five states the film shows |
| `assets/` | Those five pictures, the logo, the fonts with their licences, and the narration, a WAV file for each line |

## How the sound follows the picture

`height` says where the camera is and `pace` how fast it moves. The picture uses the first. The sound uses the second for the
rush of air and for the beat of the strings, so both speed up, slow down and stop with the camera. Every landing is a named
time (`LAND`, `STOP`, `SLAM` and so on) that the picture, the impact and the music all read. The score is original and made
with Bloodshot's own strings, choir, horns and drums.

## What the film claims

- **0.05 seconds, about a millisecond:** `bench.main` on an M4 MacBook Air. Calculating 1,000,000 formulas took 46.5, 61.7 and 36.9 ms in three runs. Changing one input below a million-cell `SUM` took 1.04, 1.16 and 1.05 ms and ran 2 of 1,000,001 formulas. The cells fill in over 46.5 ms of film.
- **The numbers around row 500,001:** the ones in that benchmark's own sheet.
- **The terminal:** what `redcell set` and `redcell read` print, with the line breaks of the second answer closed up.
- **The window:** drawn by the app itself, not by the film.

Measure again and change the film before publishing it if the engine, the command line or the window has changed.

- **175 functions:** `calc.FUNCTIONS`, listed in `docs/functions.md`.

## The narrator

`voice.py` speaks each line with [Supertonic 3](https://github.com/supertone-inc/supertonic), a free voice model (OpenRAIL-M)
that runs on this computer. The voice is synthetic. To change a line, edit it there and run it again; `LINES` in
`redcell.blood` says when each one starts.

## Taking the window pictures again

In a scratch copy of the repository, replace `app/main.blood` with `app_shots.blood` and build it. Then, for each `N` from 0 to 4,
make an empty file `/tmp/stateN` (only one at a time) and run `redcell --headless-render video/assets/appN.png --frames 4`.

## Known verifier notes

`verify` does not say `CLEAN`. What is left is meant: words that appear, jump or run off the frame on a beat, a counter
that gets wider as it grows, and red type for a few frames over a cell that is still lit. `render.sh` turns the check off for that reason.

The headline font is Noto Serif SemiBold narrowed to 76% and renamed. All fonts are under the SIL Open Font License.
