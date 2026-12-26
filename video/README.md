# The launch film

A film about Redcell, written in Blood with [Bloodshot](https://github.com/anomalyco/bloodshot).
The picture and the sound both come from the `.blood` files here; nothing is edited by hand afterwards. It runs 82 seconds:
two races with Apple Numbers, why Redcell is fast, your files, the features, your agent, what comes next, and the download.

```sh
git clone https://github.com/anomalyco/bloodshot && (cd bloodshot && ./scripts/bloodshot setup)
export BLOODSHOT=$PWD/bloodshot
video/run.sh verify          # layout and motion checks, seconds
video/render.sh redcell.mp4  # the whole film, 1920x1080 at 60 frames a second, about an hour
```

| File | What it holds |
|---|---|
| `redcell.blood` | The camera, the falling cell, the part about one cell and a million, and the order of the scenes |
| `race.blood` | The opening: a Numbers file and an Excel file in both apps, in real time |
| `tour.blood` | Files, features, the agent, the roadmap and the ending |
| `sound.blood` | The narration's times, the score, and the sounds of everything that moves or lands |
| `cell/` | A small program that draws the tumbling cell: `blood run --release cell.main -- 384 ../assets/cell` |
| `ink.blood` | The smoke behind them, drawn once and reused |
| `shots.py` | Takes the pictures of the real window again |
| `assets/` | Those pictures, the logo in eight pieces, the fonts with their licences, and the narration, a WAV file for each line |

## How the sound follows the picture

`height` says where the camera is and `pace` how fast it moves. The picture uses the first. The sound uses the second for the
rush of air and for the beat of the strings, so both speed up, slow down and stop with the camera. Every landing is a named
time (`LAND`, `STOP`, `SLAM` and so on) that the picture, the impact and the music all read. The score is original and made
with Bloodshot's own strings, choir, horns and drums.

## What the film claims

- **The races:** the medians in [benchmarks.md](../docs/benchmarks.md) for Redcell 0.1.0, from a closed app to ready. First Numbers' own kind of file, which is the fairest: 100,000 rows, 0.60 s and 1.37 s. Then the same rows from Excel, which Numbers converts first: 0.54 s and 9.51 s. All clocks run in real time. The rows that pass are rows of those files. The film also says that Numbers does more.
- **0.05 seconds:** `bench.main` on an M4 MacBook Air. Calculating 1,000,000 formulas took 46.5, 61.7 and 36.9 ms in three runs. The cells fill in over 46.5 ms of film.
- **2 formulas ran, 999,999 didn't:** the same benchmark changes one input below a million-cell `SUM`. The numbers around row 500,001 are the ones in its sheet.
- **370+ functions:** 374 in Redcell 0.1.0, and more since: `docs/functions.md`.
- **"Formulas are saved as their values.":** what Redcell says when it saves a CSV (`save_losses` in `files/files.blood`).
- **9 MB and 442 MB:** the installed size of Redcell 0.1.0, and Numbers as in benchmarks.md.
- **The agent's line:** an edit as in [agents.md](../docs/agents.md). The two pictures of the window are before and after that very edit. A window shows an agent's change about a second after it is saved.
- **Next and later:** [roadmap.md](../docs/roadmap.md).
- **The window:** drawn by the app itself, not by the film.

Check all of these again before publishing, and that the download, the address and the public source at the end are there.

## The narrator

`voice.py` speaks each line with [Supertonic 3](https://github.com/supertone-inc/supertonic), a free voice model (OpenRAIL-M)
that runs on this computer. The voice is synthetic. To change a line, edit it there and run it again; `LINES` in
`sound.blood` says when each one starts.

## Taking the window pictures again

Build the app and the command line tool, then run `python3 video/shots.py path/to/the/app path/to/redcell`.

## Known verifier notes

`verify` does not say `CLEAN`. What is left is meant: words that appear, jump or run off the frame on a beat, a counter
that gets wider as it grows, and red type for a few frames over a cell that is still lit. `render.sh` turns the check off for that reason.

The headline font is Noto Serif SemiBold narrowed to 76% and renamed. All fonts are under the SIL Open Font License.
