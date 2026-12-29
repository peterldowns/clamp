<img src="assets/logo.png" alt="clamp" width="320">

# clamp

clamp ("cli, amped") is a toolkit for writing command-line programs in
[Blood](https://github.com/anomalyco/blood). You describe your commands as Blood
types. clamp uses that one definition to parse arguments, print help, and
complete commands in the shell.

## Example

```blood
namespace greet

/// Say hello or goodbye.
@derive(cli.Command)
pub enum Command {
    /// Greet someone by name.
    Hello(HelloArgs),
    /// Say goodbye.
    Bye,
}

@derive(cli.Command)
pub struct HelloArgs {
    @cli.Command(short: "s", default: "plain", help: "How to say it")
    style: Style,
    @cli.Command(positional: true, help: "Who to greet")
    name: str,
}

@derive(Copy, cli.Value)
pub enum Style { Plain, Loud }

pub fn main() -> u8 needs { std.sys.Env, std.sys.Stdio } fails { std.sys.IoError } {
    let app = clamp.App {
        name: "greet",
        version: "1.0.0",
        examples: [clamp.Example { command: "hello", invocation: "greet hello --style loud Ada" }],
    }
    clamp.run<Command>(app, dispatch)?
}

priv fn dispatch(command: Command) -> u8 needs { std.sys.Stdio } fails { std.sys.IoError } {
    let text = match command {
        Command.Hello(args) => match args.style {
            Style.Plain => "Hello, ${args.name}.",
            Style.Loud => "HELLO, ${args.name}!",
        },
        Command.Bye => "Goodbye.",
    }
    std.sys.Stdio.write_out("$text\n")?
    0
}
```

`dispatch` receives a typed value and returns the exit code.

```console
$ greet hello --style loud Ada
HELLO, Ada!

$ greet hello --help
Greet someone by name.

Usage: greet hello [OPTIONS] <NAME>

Arguments:
  <NAME>  Who to greet

Options:
  -s, --style <STYLE>  How to say it [default: plain] [possible values: plain, loud]
  -h, --help           Print help

Examples:
  greet hello --style loud Ada

$ greet hello --stlye loud Ada
error: unexpected argument '--stlye' found

  tip: a similar argument exists: '--style'

Usage: greet hello [OPTIONS] <NAME>

For more information, try '--help'.
```

## What you get

- **One definition.** A type with `@derive(cli.Command)` supplies the parser,
  the help text, and the completion candidates.
  [Commands and arguments](docs/commands.md)
- **Completion that follows the binary.** The Bash, Zsh, and Fish scripts ask
  the installed program for its rules each time you press Tab. Add a command,
  rebuild, and the script you already installed offers it.
  [Shell completion](docs/completion.md)
- **Offline guides.** Ship short Markdown pages inside your program. `guide`
  styles them in a terminal and prints plain Markdown to a pipe.
  [Guides](docs/guides.md)
- **Organized help.** Put commands under named headings and attach examples to
  the command they explain. [Help and version output](docs/help.md)
- **Version with a commit.** Pass your build's commit and `--version` prints
  `1.0.0+commit.a1b2c3d`.
- **In-memory tests.** Run your whole CLI in a Blood test, with no built binary.
  Another test can report examples and headings that name a command you renamed.
  [Testing](docs/testing.md)

Argument parsing, the base help text, and typo tips come from Blood's standard
`std.cli`. clamp adds the live completion scripts, guides, command headings,
examples, colored help, and commit metadata.

## For people and AI agents

CLIs built with clamp are designed for both people and AI agents. A person gets
color, tips, and Tab completion. An agent working from a shell can learn the
program from `--help` and `guide list`, reads plain text when output is piped,
and gets an exit code of 2 with the valid choices when it passes a bad value.

To check this, we gave five models the [demo program](demo/main.blood) with no
other documentation. Each did a few tasks with it, then wrote a candid review of
how easy it was to figure out. This was one run per model, so treat the scores
as anecdotes.

| Model | Rating |
| --- | --- |
| [Claude Opus 5.6](demo/reviews/results/opus.md) | 8/10 |
| [GPT-6.2 Sol](demo/reviews/results/gpt.md) | 8/10 |
| [Kimi K3.1 Pro](demo/reviews/results/kimi.md) | 8/10 |
| [Gemini 4 Neon](demo/reviews/results/neon.md) | 7/10 |
| [DeepSeek V4 Pro](demo/reviews/results/deepseek.md) | 7/10 |

> The offline guides give precise counting rules and a copyable JSON example.
>
> GPT-6.2 Sol, on what works best

> The built-in `guide` subcommand combined with explicit defaults and possible
> values in `--help` makes core usage and semantics immediately clear.
>
> Gemini 4 Neon, on what works best

All five raised the same weakness: the program printed a completion script but
didn't say how to install it. Since those reviews, `completion --help` and the
script itself give the steps. The [prompt and script](demo/reviews/) are in the repository.

## Install

You need Blood 0.0.26 and Clang 16 or newer. In a Blood project, run this with
a tag or full commit SHA in place of `REF`:

```sh
blood pkg add github:peterldowns/clamp@REF --path clamp --caps Env,Fs,Stdio
```

With a tag, this adds the following dependency to `package.blood`:

```blood
Dep { name: "clamp", source: .Git { url: "https://github.com/peterldowns/clamp.git", tag: "REF", path: "clamp" }, caps: [.Env, .Fs, .Stdio] }
```

clamp uses `.Env` and `.Stdio` to read arguments and print. It needs `.Fs` for
`clamp.load_guides`, which reads guide files from disk.

## Comparison

These libraries target Go, Rust, and Python, so they aren't direct alternatives
in a Blood program. The table shows how clamp's features line up with theirs.
It was checked in December 2026 against the versions listed.

| Library | Commands defined by | Shell completion | Named headings for commands | Examples in help | Typo tips |
| --- | --- | --- | --- | --- | --- |
| **clamp** (Blood) | Derived types | Bash, Zsh, Fish; asks the program | Yes | Per-command list | Commands and options |
| [cobra] 1.10 (Go) | `Command` values and flag calls | Bash, Zsh, Fish, PowerShell; asks the program | Yes | Per-command text | Commands |
| [kong] 1.17 (Go) | Tagged structs | Separate packages, such as [kong-completion] | Yes | Free text | Commands and options |
| [clap] 4.6 (Rust) | Derived types or a builder | [clap_complete]: static scripts for five shells; asking the program is [unstable][clap-dynamic] | One heading for all | Free text | Commands and options |
| [argh] 0.1 (Rust) | Derived types | [argh_complete]: static scripts for Bash, Zsh, Fish, Nushell | No | Per-command list | Optional feature |
| [usage-rs] 7.8 (Rust) | Derived types | [Six shells][usage-completion]; asks the program | Yes | Per-command list | Commands and options |
| [argparse] (Python 3.15) | Builder calls | Separate packages, such as [argcomplete] | One heading for all | Free text | Commands and choices |
| [click] 8.5 (Python) | Decorated functions | [Bash, Zsh, Fish, PowerShell][click-completion]; asks the program | No; one `Commands` list | Free text | Commands and options |

Where the others match or go further:

- cobra, click, and usage-rs also complete by asking the program, so their
  installed scripts pick up new commands too.
- cobra, clap, click, and usage-rs support PowerShell. clamp doesn't.
- cobra, click, and usage-rs let you compute completion values in your own
  code. clamp completes the names and values in your types, or a file name.
- cobra generates man pages. clap does with `clap_mangen`, and usage-rs does
  with the `usage` command. clamp doesn't.
- kong and usage-rs can read settings from configuration files, and cobra pairs
  with viper to do it. clamp reads only arguments and environment variables.
- Six of the seven have a version flag that prints any string you give it, so a
  commit fits there too. argh leaves the flag to you.

Guides are clamp's clearest difference. None of the seven documents a built-in
command for Markdown guide pages. cobra comes closest: a command with no action
becomes an "additional help topic" with plain text.

### Performance

[demo/bench](demo/bench) has the same program written with all eight libraries
and the script that measures them.

Time from spawn to exit for `stats --format json`, on an Apple M4:

| Library | Median | Binary |
| --- | ---: | ---: |
| argh | 1.36 ms | 0.45 MB |
| usage-rs | 1.38 ms | 0.72 MB |
| clap | 1.44 ms | 1.10 MB |
| **clamp** | **1.48 ms** | **1.18 MB** |
| cobra | 2.24 ms | 4.89 MB |
| kong | 2.49 ms | 6.10 MB |
| argparse | 21.69 ms | Python |
| click | 22.56 ms | Python |

clamp starts about 0.1 ms behind the three Rust libraries, 1.5 times as fast as
the Go ones and 15 times as fast as the Python ones. Each figure is the middle of
three runs of 300 rounds, with every program built with stock release settings.

## More

- [Commands and arguments](docs/commands.md)
- [Help and version output](docs/help.md)
- [Shell completion](docs/completion.md)
- [Guides](docs/guides.md)
- [Testing](docs/testing.md)
- [Working on clamp](docs/development.md)
- [demo/](demo/main.blood): a short program in one file
- [examples/textsize/](examples/textsize/README.md): a complete application
- [Teaser video](demo/video/)

[cobra]: https://pkg.go.dev/github.com/spf13/cobra
[kong]: https://github.com/alecthomas/kong
[kong-completion]: https://github.com/jotaen/kong-completion
[clap]: https://docs.rs/clap/latest/clap/
[clap_complete]: https://docs.rs/clap_complete/latest/clap_complete/
[clap-dynamic]: https://docs.rs/clap_complete/latest/clap_complete/env/index.html
[argh]: https://github.com/google/argh
[argh_complete]: https://docs.rs/argh_complete/latest/argh_complete/
[usage-rs]: https://usage.jdx.dev/rust/
[usage-completion]: https://usage.jdx.dev/rust/completions
[argparse]: https://docs.python.org/3/library/argparse.html
[argcomplete]: https://pypi.org/project/argcomplete/
[click]: https://click.palletsprojects.com/en/stable/
[click-completion]: https://click.palletsprojects.com/en/stable/shell-completion/
