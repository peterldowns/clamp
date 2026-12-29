# clamp teaser

Two cuts of one film, rendered at 60 fps with [Bloodshot](https://github.com/anomalyco/bloodshot):

- **Wide**, `clamp_teaser.blood`: 38.5 seconds, 1920x1080, for desktop, YouTube and the README.
- **Tall**, `clamp_teaser_tall.blood`: 27 seconds, 1080x1920, for phones. One idea per screen, large
  type, captions that work on mute, and a first frame that already reads. Everything that matters
  sits in the middle 1080x1350, so it also crops to 4:5.

Picture and sound read the same cues. The tall cut reuses the wide cut's data, type and sounds.

```sh
export BLOODSHOT_DIR=/path/to/bloodshot
demo/video/render.sh wide          # writes demo/video/out/clamp-teaser.mp4
demo/video/render.sh tall          # writes demo/video/out/clamp-teaser-tall.mp4
demo/video/render.sh tall verify   # Bloodshot's frame checks
ffmpeg -i demo/video/out/clamp-teaser-tall.mp4 -vf crop=1080:1350:0:285 -crf 16 -c:a copy \
    demo/video/out/clamp-teaser-4x5.mp4
```

Set the checkout up first with `./scripts/bloodshot setup`. The film needs macOS for the New York typeface.
`workspace.blood` keeps the film out of the demo package's build.

## Shots, wide cut

Cuts fall on a 120 BPM grid. White paper, black ink, red accents; the score is in D major.

| Time | Picture | Sound |
| --- | --- | --- |
| 0.0–1.5 | `cli-amped` types; two jaws close and squeeze it to `clamp` | key ticks, swell |
| 1.5–3.0 | The instrument slides in beside `CLAMP.` | hit and a rising chord |
| 3.0–4.0 | Red card: `REPLACED.` | hit |
| 4.0–6.0 | Seven libraries appear and are struck out; `CLAMP` lands at 5.5 | chimes begin; a tick per name, a ratchet per strike |
| 6.0–10.0 | The command enum, then `main`, from `demo/main.blood` | a tick per line |
| 10.0–11.0 | Red card: `GET HELP.` | swell into hit |
| 11.0–13.0 | `textsize --help`; at 12.0 the rows written as doc comments light up | a tick per line, a lock at 12.0 |
| 13.0–15.0 | `textsize stats --help` | a tick per line |
| 15.0–16.0 | Red card: `PRESS TAB.` | swell into hit |
| 16.0–19.5 | Tab completes a command, a flag and a value; the command runs | thock per Tab, click per choice |
| 19.5–20.5 | Red card: `READ ON.` | swell into hit |
| 20.5–25.5 | Guide list, one guide as Markdown, then as the reader sees it | a hit per view |
| 25.5–26.5 | Red card: `AGENTS TOO.` | swell into hit |
| 26.5–30.5 | What five models said on first use, from `demo/reviews/` | a rising chime per row |
| 30.5–31.0 | Blank | digital silence |
| 31.0–34.0 | Startup time counts down; all eight libraries as bars | hit and chord, ticks slowing with the count |
| 34.0–35.5 | Four-number summary | a lock per number |
| 35.5–38.5 | End card with the instrument | hit and chord, tail |

## Changing it

- **Benchmark figures:** `BENCH`, from `demo/bench/bench.py`. The headline, bars, order and ratio all follow it.
- **Code on screen:** `DERIVE_CODE` and `MAIN_CODE` are copies of `demo/main.blood`. Update them together.
- **Help and guide text:** `ROOT_HELP`, `STATS_HELP`, `MENU`, `TOPICS` and `GUIDE_SOURCE` are what the demo prints.
- **The instrument:** `assets/clamp-steel.png`; `render.sh` can copy `clamp-red.png` instead.
- **Reviews:** `PRAISE` and the headline hold verbatim excerpts, shared by both cuts. Take new ones from `demo/reviews/results/`.
- **Colours and harmony:** the palette constants and `HARMONY`.
- **Timing:** the `T_*` cues. Ticks follow the picture.
- **Reusable pieces:** `number`, `red_card`, `header`, `bar`, `glow`, `code_scene`, `menu_row`.

`verify` reports display type as red on red because it compares glyphs with their own halo, dims
the struck-out names on purpose, and reports hard cuts inside a scene as pops. These are intended, so `render.sh` renders with `--no-verify`. Clip,
overlap and overflow counts should stay at 0.
