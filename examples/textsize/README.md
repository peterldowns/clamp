# textsize

A complete command-line program built on [clamp](../../README.md). It counts
Unicode code points, UTF-8 bytes, and words separated by whitespace. Combining
marks count as separate code points.

## Build and run

From the repository root, with [mise](https://mise.jdx.dev/):

```sh
mise trust
mise run build
```

This writes `examples/textsize/bin/textsize`, which mise adds to your `PATH`
inside the repository. If your shell doesn't activate mise, use the full path.

```sh
textsize 'café 🩸'                    # 6
textsize --bytes 'café 🩸'            # 10
textsize words 'one  two three'       # 3
textsize stats 'café 🩸'              # all three counts as text
textsize inspect stats --format json 'café 🩸'
textsize --log-level info --log-format json stats 'café 🩸'
textsize help inspect stats
textsize guide measurements
textsize --version
```

`mise run test` runs the Blood tests for the whole workspace, then checks the
built executable with [scripts/test-cli.sh](scripts/test-cli.sh).

## What to look at

- [main.blood](main.blood) defines the commands and the `clamp.App`. `bytes`
  and `words` share one argument struct. `stats` adds `--format`, a typed enum.
  `inspect` nests another command enum and reuses the same structs.
- `Invocation` holds `--log-level` and `--log-format`, which work with every
  command. `run` uses them to set up one logger before it calls `dispatch`.
- [measure.blood](measure.blood) has the counting functions. They take plain
  values and declare `needs { std.Log }`, so the caller decides where log lines
  go. Tests use the silent `std.Log.Null`.
- [guides/](guides/) holds the guide cards, listed in
  [topics.yaml](guides/topics.yaml).
- [scripts/build.sh](scripts/build.sh) embeds the cards and the current Git
  commit. It adds `.dirty` when the checkout has uncommitted changes and uses
  `unknown` without Git. It generates `release_main.blood`, which Git ignores.
- [main_tests.blood](main_tests.blood) runs the program in memory through
  `clamp.run`. It also checks that every example and command group names a real
  command.

To preview guide edits without a build, run this from `examples/textsize`:

```sh
blood run -- guide measurements
```
