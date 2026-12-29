# textsize

A small Blood CLI that counts Unicode code points in a string. Pass
`--bytes` to count UTF-8 bytes. Combining marks count as separate code points.

## Build, test, and lint

Use [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26),
[Clang 16 or newer](https://blood-lang.org/), and [mise](https://mise.jdx.dev/).
Install Blood with the official installer and make sure `blood --version`
works in your shell. The Blood package manifest pins the compiler version.

```sh
mise trust
mise run build
mise run test
mise run lint

./textsize 'café 🩸'          # 6
./textsize --bytes 'café 🩸'  # 10
./textsize --help
```

## Editors

In VS Code, open this directory and install the recommended
[Blood extension](https://marketplace.visualstudio.com/items?itemName=legacycodehq.blood).
The workspace selects Blood's built-in language server. Launch VS Code from a
shell with Blood on `PATH` using `code .` if the app cannot find the compiler.

For Vim with [yegappan/lsp](https://github.com/yegappan/lsp), associate `*.blood`
with the `blood` filetype and register `blood lsp` for that filetype. Use
`package.blood` and `workspace.blood` as project root markers.
