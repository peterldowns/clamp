# textsize

A small Blood CLI that counts Unicode code points, UTF-8 bytes, and words
separated by whitespace. Combining marks count as separate code points.
The demo uses [cliapp](cliapp/main.blood), a reusable Blood package that adds
terminal help, docs links, examples, and build metadata to Blood's standard CLI.

## Build, test, and lint

Use [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26),
[Clang 16 or newer](https://blood-lang.org/), and [mise](https://mise.jdx.dev/).
Install Blood with the official installer and make sure `blood --version`
works in your shell. The workspace manifest pins the compiler version.

```sh
mise trust
mise run build
mise run test
mise run lint

./bin/textsize 'café 🩸'          # 6
./bin/textsize --bytes 'café 🩸'  # 10
./bin/textsize bytes 'café 🩸'    # 10
./bin/textsize words 'one  two three'  # 3
./bin/textsize stats 'café 🩸'    # all three counts as text
./bin/textsize stats --format json 'café 🩸'
./bin/textsize --help
./bin/textsize inspect stats --format json 'café 🩸'
./bin/textsize help inspect stats
./bin/textsize inspect stats --help
./bin/textsize guide
./bin/textsize guide list
./bin/textsize guide measurements
./bin/textsize --version
```

The build script embeds the current Git commit in the executable. It adds
`.dirty` when the checkout has uncommitted changes and uses `unknown` when
Git metadata is unavailable. The generated Blood entry point lives in
`release_main.blood`, which Git ignores. The build writes `bin/textsize`.
The executable links to this README in the repository root.

### Testing cliapp

Run `blood test` from the repository root. It needs no prebuilt `textsize`
binary. The [cliapp fixture](cliapp/main_tests.blood) calls the public runner
with Blood's in-memory argument, environment, and standard I/O services.
It checks typed dispatch, nested examples, help and version output, terminal
color, exit codes, and dynamic completion for all three shells. The
[textsize tests](main_tests.blood) also call the demo through the runner.

The [shell probes](cliapp/completion_tests.blood) exercise the generated scripts
with Bash, Zsh, and Fish when each is on `PATH`. Blood reports a skip for an
unavailable shell. `mise run test` additionally builds the executable and
checks the Git-stamped version and the real process entry point.

### Shell completion

Put the repository's `bin` directory on your `PATH`, then load the script for
your shell.

- For Bash, save and load the script with
  `textsize completion bash > ~/.textsize-completion.bash && source ~/.textsize-completion.bash`.
- For Zsh, run `mkdir -p ~/.zfunc && textsize completion zsh > ~/.zfunc/_textsize`,
  then add `fpath=(~/.zfunc $fpath)` before `compinit` in your `~/.zshrc`.
- For Fish, run `mkdir -p ~/.config/fish/completions && textsize completion fish > ~/.config/fish/completions/textsize.fish`.

The installed script queries the running executable through `__complete` on
each Tab. It loads the current shell rules from Blood's command tree, flags,
and declared values. A rebuilt binary can add commands without replacing the
installed script. `--completions <shell>` also generates this script.
Set `show_completion: false` in `cliapp.App` to hide the command from root
help and shell suggestions. Users can still invoke it directly.
Application-specific completion callbacks, such as pgmigrate's migration ID
lookup, are outside this API.

## Using cliapp in another CLI

Add `cliapp` as a workspace package and declare it as a local dependency
with `.Env` and `.Stdio` capabilities. See [this workspace](workspace.blood)
and [the demo manifest](package.blood).

1. Describe the arguments with `@derive(cli.Command)` on a struct. Use a
   derived enum for subcommands, with a typed argument payload for each variant.
2. In `main`, call `cliapp.run<Command>(app, dispatch)`. Set the name, version,
   docs URL, and example invocations once in `cliapp.App`. Pass your CI or build
   script's revision as `commit` to include it in `--version`.
3. Map the decoded command to an application operation in `dispatch`, then
   turn the result into CLI output and an exit code. See [the example adapter](main.blood).

### Guide sources

Set `App.guides` to a `Vec<cliapp.GuideTopic>` from any source. For an
inline guide, construct the card directly.

```blood
let app = cliapp.App {
    name: "example",
    version: "1.0.0",
    guides: [
        cliapp.GuideTopic {
            topic: "overview",
            summary: "Get started.",
            markdown: "# Getting started\n\nRun `example --help` to see the commands.\n",
        },
    ],
}
```

An app can also generate its cards, embed them at build time, or supply its
own loader. The optional `cliapp.load_guides("guides")` helper reads a
[topics.yaml](guides/topics.yaml) mapping of topic IDs to one-line summaries
and a matching `<topic>.md` for each entry. Calling that helper requires
`std.sys.Fs` in the application. Inline and embedded cards use the runner's
usual environment and standard I/O services.

With a nonempty list, cliapp registers `guide`, lists aligned summaries and
usage hints with `guide list`, and offers topics in help and shell completion.
Bare `guide` opens `overview` when present and otherwise lists topics. The demo uses the
YAML loader during the build and embeds the cards in `bin/textsize`. Edit
the files in [guides/](guides/) and rebuild, or run
`blood run -- guide <topic>` from the repository root to preview edits.

Guide cards use Blood's Markdown ANSI renderer on terminals. Redirected
output stays Markdown. Set `NO_COLOR=1` for Markdown on a terminal too.
Applications that render guide cards themselves can call
`cliapp.render_guide(markdown, width, color)`.

### Help and command organization

The same command definition drives parsing, help, and shell completion. Help
and errors use color on their respective terminals and honor `NO_COLOR` and
`TERM=dumb`. The root help page shows the app's docs link and version. Use
`-- help` to pass the literal word `help` as a root
operand.

In the demo, `bytes` and `words` share a positional-only argument struct.
`stats` has its own struct with `--format`. Its `OutputFormat` enum
derives `cli.Value`, so Blood validates `text` and `json` and offers both
in help and completion.

For nested commands, make a parent variant carry another derived command enum.
The demo's `Inspect(InspectCommand)` does this and reuses the existing
`TextOperand` and `StatsArgs` types. Set `Example.command` to the full
space-separated path to attach an example to that page. The demo uses
`"inspect"` for group help and `"inspect stats"` for a child. Omit
`command` for root help.

Set `App.command_groups` to give a help page named sections. Each
`cliapp.CommandGroup { title, commands }` lists root commands by name or
alias. Set `parent` to a space-separated path to group a subcommand's own
children. Sections follow the configured order and commands keep their
declaration order within each section. The first matching section wins, and
ungrouped commands appear under `Commands`.

Keep the operation in application code. [The measurement function](measure.blood)
takes plain values, so a test or another interface can call it without parsing
CLI flags. A future action layer can own typed inputs, outputs, and permission
checks. Each interface can establish the caller's identity and pass it to that
shared layer so the same policy applies regardless of how the request arrives.

## Editors

In VS Code, open this directory and install the recommended
[Blood extension](https://marketplace.visualstudio.com/items?itemName=legacycodehq.blood).
The workspace selects Blood's built-in language server. Launch VS Code from a
shell with Blood on `PATH` using `code .` if the app cannot find the compiler.

For Vim with [yegappan/lsp](https://github.com/yegappan/lsp), associate `*.blood`
with the `blood` filetype and register `blood lsp` for that filetype. Use
`package.blood` and `workspace.blood` as project root markers.
