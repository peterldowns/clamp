# Working on clamp

You need [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26),
Clang 16 or newer, and [mise](https://mise.jdx.dev/). `workspace.blood` pins the
compiler version.

## Layout

| Path | Contents |
| --- | --- |
| [clamp/](../clamp/) | The library. This is the folder other projects depend on. |
| [demo/](../demo/) | A one-file program, the library comparison in `bench/`, and the teaser in `video/` |
| [examples/textsize/](../examples/textsize/README.md) | A complete application with guide files and a release build |
| [examples/migrations/](../examples/migrations/README.md) | A small program whose completion values come from files |
| [docs/](../docs/) | These pages |

The root is a workspace with no program of its own, so name the one to run:

```sh
blood run demo.main -- stats 'hello world'
```

## Check your changes

```sh
blood check
blood lint
blood test
```

These cover every package in the workspace. The completion tests run the
generated scripts in Bash, Zsh, and Fish, and skip any shell that isn't on your
`PATH`. `mise.toml` pins a version of Fish for them. If your shell doesn't
activate mise, run `mise exec -- blood test` to include it.

```sh
mise trust
mise install
mise run build
mise run test
```

`mise run build` builds the textsize example. `mise run test` builds it, runs the
Blood tests, and checks the executable itself: its output, exit codes, version,
and completion scripts.

## Editors

In VS Code, open this folder and install the recommended
[Blood extension](https://marketplace.visualstudio.com/items?itemName=legacycodehq.blood).
The workspace settings select the compiler's language server. If VS Code can't
find Blood, start it with `code .` from a shell where `blood --version` works.

In Vim with [yegappan/lsp](https://github.com/yegappan/lsp), set the filetype of
`*.blood` to `blood`, register `blood lsp` for it, and use `package.blood` and
`workspace.blood` as root markers.
