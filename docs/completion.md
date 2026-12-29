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
you press Tab, it runs `ship __complete <shell>` and uses the rules that come
back. Those rules come from the same types that parse the arguments, so a rebuilt
program offers its new commands and values without a new script.

This also means each Tab starts your program once. clamp answers `__complete`
before it calls `dispatch`, but anything your `main` does before `clamp.run`
still runs, so keep that short and don't print from it.

## What it completes

- Commands, aliases, and options
- Values of enums that derive `cli.Value`
- Guide topics
- File names, directory names, or a fixed list of words, with the `complete`
  [attribute](commands.md#attributes)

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
  names from the second Tab in each shell session.

You can't supply a function that computes candidates, such as a list of records
from a database. PowerShell and other shells aren't supported.

## Hide the command

Set `show_completion: false` in `clamp.App` to leave `completion` out of help and
suggestions. It still works when typed. `--completions <shell>` prints the same
script.
