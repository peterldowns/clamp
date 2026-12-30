This repository is `clamp`, a CLI toolkit for the Blood language. The root is a workspace (`workspace.blood`) with no package of its own.

- `clamp/`: the library. Users depend on this folder, so keep example code out of it.
- `demo/`: the short program shown in the README and teaser. `demo/bench/` has the same CLI written with seven other libraries; `demo/video/` is the teaser film.
- `examples/textsize/`: a complete application built on clamp, with guide files, embedded build metadata, and shell checks.
- `examples/migrations/`: a small program that computes completion values from the files in a directory.
- `docs/`: reference pages linked from `README.md`. Keep the README short and put detail there.

Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` from the root after edits (both cover every member and auto-sync disk). `mise run test` also builds `examples/textsize`, checks the executable, and puts Fish on `PATH` so that its completion test runs.
With no root entry, name the program to run: `blood run demo.main -- stats 'hello'`.
