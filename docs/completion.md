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

Other text values fall back to the shell's own file completion.

You can't supply a function that computes candidates, such as a list of records
from a database. PowerShell and other shells aren't supported.

## Hide the command

Set `show_completion: false` in `clamp.App` to leave `completion` out of help and
suggestions. It still works when typed. `--completions <shell>` prints the same
script.
