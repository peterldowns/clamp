# clamp teaser

A 25 second, 1920x1080, 60 fps film rendered with [Bloodshot](https://github.com/anomalyco/bloodshot).
Everything is in `clamp_teaser.blood`; picture and sound read the same cue functions.

```sh
BLOODSHOT_DIR=/path/to/bloodshot demo/video/render.sh          # writes demo/video/out/clamp-teaser.mp4
BLOODSHOT_DIR=/path/to/bloodshot demo/video/render.sh verify   # Bloodshot's frame checks
```

Set the checkout up first with `./scripts/bloodshot setup`. The film needs macOS for the New York typeface.
`workspace.blood` keeps the film out of the demo package's build.

## Shots

Cuts fall on a 120 BPM grid.

| Time | Picture | Sound |
| --- | --- | --- |
| 0.0–1.5 | `cli-amped` types; two jaws close and squeeze it to `clamp` | key ticks, swell |
| 1.5–3.0 | `CLAMP.` | heaviest hit |
| 3.0–4.0 | Red card: `REPLACED.` | hit |
| 4.0–6.0 | Seven libraries appear and are struck out; `CLAMP` lands at 5.5 | a tick per name, a ratchet per strike, hit |
| 6.0–8.0 | The command enum from `demo/main.blood` | hit, a tick per line |
| 8.0–10.0 | `main`, `clamp.App`, `clamp.run` | hit, a tick per line |
| 10.0–11.0 | Red card: `PRESS TAB.` | swell into hit |
| 11.0–14.5 | Tab completes a command, a flag and a value; the command runs | thock per Tab, click per choice |
| 14.5–17.0 | `guide list`, then `guide measurements` | hit, swell to the cut |
| 17.0–17.5 | Black | digital silence |
| 17.5–20.5 | Startup time counts down; all eight libraries as bars | heavy hit, ticks slowing with the count |
| 20.5–22.0 | Four-number summary | hit, a lock per number |
| 22.0–25.0 | End card | heavy hit, tail |

## Changing it

- **Benchmark figures:** `BENCH`, from `demo/bench/bench.py`. The headline, bars, order and ratio all follow it.
- **Code on screen:** `DERIVE_CODE` and `MAIN_CODE` are copies of `demo/main.blood`. Update them together.
- **Timing:** the `T_*` cues. Ticks follow the picture.
- **Reusable pieces:** `number`, `red_card`, `header`, `bar`, `glow`, `code_scene`, `menu_row`.

`verify` reports display type as red on red because it compares glyphs with their own halo, and reports
the menus' hard cuts as pops. Both are intended, so `render.sh` renders with `--no-verify`. Clip,
overlap and overflow counts should stay at 0.
