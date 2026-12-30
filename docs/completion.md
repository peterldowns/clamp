# Shell completion

Every clamp program has a `completion` command that prints a script for Bash,
Zsh, or Fish. The commands below install it for a program named `ship`. The
program must be on your `PATH`.

## Install the script

Bash:

```sh
ship completion bash > ~/.ship-completion.bash
echo 'source ~/.ship-completion.bash' >> ~/.bashrc
```

Zsh:

```sh
mkdir -p ~/.zfunc
ship completion zsh > ~/.zfunc/_ship
```

Then add this to `~/.zshrc`, or put the `fpath` line before the `compinit` call
you already have:

```sh
fpath=(~/.zfunc $fpath)
autoload -Uz compinit && compinit
```

Zsh loads this file by its name, so keep the leading underscore. Running
`source` on the script doesn't work in Zsh.

Fish:

```sh
mkdir -p ~/.config/fish/completions
ship completion fish > ~/.config/fish/completions/ship.fish
```

Open a new shell afterward.

Your users get these steps from the program, with its own name filled in:
`ship completion --help` lists all three shells, and each script starts with a
comment for its own. clamp prints the script and never edits shell files itself.

## How it stays current

The installed script contains no commands or options from your program. Each time
you press Tab, it runs `ship __complete <shell>` with the command line up to the
cursor, and uses the rules or values that come back. The rules come from the same
types that parse the arguments, so a rebuilt program offers its new commands and
values without a new script.

This also means each Tab starts your program once. clamp answers `__complete`
before it calls `dispatch`, but anything your `main` does before `clamp.run`
still runs, so keep that short and don't print from it.

## What it completes

- Commands, aliases, and options
- Values of enums that derive `cli.Value`
- Guide topics
- File names, directory names, or a fixed list of words, with the `complete`
  [attribute](commands.md#attributes)
- Values that [your own code computes](#compute-values-in-your-code)

| `complete` | Tab offers |
| --- | --- |
| Not set | The values of a `cli.Value` enum, or file names for other types |
| `"files"` | File names |
| `"dirs"` | Directory names |
| `"none"` | Nothing. Use it for free text, such as a message. |
| `"beta stable"` | Those words |

`std.cli` writes the rules for each shell, and they differ in a few places:

- In Bash, using `"none"` anywhere in a program also stops file names for
  positional arguments that don't set `complete`. Set `"files"` on the ones that
  take a file.
- In Zsh, the first word after a program that has commands completes only
  commands and options. `completion` and `guide` count, so this includes a
  program with no commands of its own.
- Bash 3.2, which macOS installs as `/bin/bash`, applies `"none"` and quotes file
  names from the second Tab in each shell session. On the first Tab, it also
  offers file names in place of an empty list of computed values.

PowerShell and other shells aren't supported.

## Compute values in your code

Some values are only known when someone presses Tab, such as the builds in a
directory. Write a function that finds them, and register it beside the command
that takes them:

```blood
@derive(cli.Command)
pub struct Deploy {
    @cli.Command(positional: true, complete: "none")
    build: str,
    @cli.Command(complete: "none")
    after: Option<str>,
}

pub fn Deploy.complete(mut tab: clamp.Tab) needs { std.sys.Fs } {
    tab.args(builds)
    tab.flag("after", builds)
}

/// Offer the builds in the `--store` directory.
priv fn builds(line: clamp.Line) -> Vec<clamp.Candidate> needs { std.sys.Fs } {
    let options = line.shared<Options>() ?? Options { store: "." }
    let found: Vec<clamp.Candidate> = []
    for entry in std.sys.Fs.list(options.store) ?? [] {
        found.push(clamp.Candidate { value: entry.name.clone(), description: "in ${options.store}" })
    }
    found
}
```

Then connect the commands to the program, as `dispatch` does for running them:

```blood
pub fn run() -> u8 needs { std.sys.Env, std.sys.Fs, std.sys.Stdio } {
    clamp.run_with_completions<Invocation>(app(), complete, dispatch)
}

priv fn complete(mut tab: clamp.Tab) needs { std.sys.Fs } {
    tab.command("deploy", Deploy.complete)
    tab.command("logs", Logs.complete)
}
```

`run_with_completions` otherwise works like `clamp.run`. The calls match cobra's:

| clamp | cobra |
| --- | --- |
| `tab.args(builds)` | `cmd.ValidArgsFunction = builds` |
| `tab.flag("after", builds)` | `cmd.RegisterFlagCompletionFunc("after", builds)` |
| `tab.command("deploy", Deploy.complete)` | `root.AddCommand(deployCmd)` |

- `tab` refers to the command it was passed to. A group such as `logs` calls
  `tab.command` for its own subcommands, and several commands can share one
  function.
- Outside every `tab.command`, `tab` refers to the program itself and its
  [options shared by every command](commands.md#options-for-every-command).
- Name an option as a user types it, without the dashes.
- A function's answer is exactly what Tab offers. Everything else keeps the
  completion that its type and its `complete` attribute give it.
- A function can't fail, so decide what an error means. Here `?? []` offers
  nothing.

Set `complete: "none"` on the arguments you compute. The attribute applies when
no function is asked, such as after an option that the program doesn't have.

A test can [catch names that a rename left behind](testing.md#check-computed-values).

`clamp.Line` describes the command line up to the cursor:

| Member | Contents |
| --- | --- |
| `argument` | The field being filled, as your struct spells it: `"build"`, `"dry_run"` |
| `command` | The command, without aliases: `"deploy"`, `"logs show"`. Empty at the root |
| `prefix` | The part of the value already typed. You don't need to filter by it. |
| `args<S>()` | The command's arguments so far, read into a struct |
| `shared<S>()` | The [options for every command](commands.md#options-for-every-command) so far, read into a struct |

`S` can be the struct you parse with, or a smaller one that repeats some of its
fields. Both methods include defaults and `env` values, and leave out the value
under the cursor. The line is unfinished, so arguments may be missing. A missing
`str` reads as `""`. If another required type is missing, the method fails, so
read a struct without that field.

To pass the shared options to `shared`, give them a struct of their own:

```blood
@derive(cli.Command)
pub struct Invocation {
    options: Options,
    command: Command,
}
```

The [migrations example](../examples/migrations/ops.blood) keeps each command's
arguments, action, and completion together. It skips values already on the line
and finds its directory from an option, the environment, or a configuration file.
[Testing](testing.md#check-computed-values) shows how to test such a function.

### What to expect

- The function runs on every Tab, so keep it quick. Don't print from it: the shell
  script ignores an answer with other text on standard output before it, so that
  Tab falls back to file names or nothing. Standard error is discarded.
- Candidates are never run as shell code. Spaces, quotes, `$`, and other special
  characters are quoted when they are inserted. A candidate that contains a line
  break or another control character is left out.
- `~` and exported variables on the command line are filled in, so
  `--store ~/builds` works. Command substitutions such as `$(pwd)` aren't run and
  stay as text.
- Zsh and Fish show descriptions. Bash shows only the values.
- The shell adds a space after a completed value.
- A computed value that `conflicts` with the rest of the line gets no candidates.
- An option with `require` gets computed values only once the option it requires
  is on the line. Until then, the rest of that line doesn't get them either. An
  option that takes two values at once never does.

Computed values need a script printed by clamp 0.2 or later. A script from clamp
0.1 still completes everything else. To update it, repeat the
[install step](#install-the-script) that writes the script.

## Hide the command

Set `show_completion: false` in `clamp.App` to leave `completion` out of help and
suggestions. It still works when typed. `--completions <shell>` prints the same
script.
