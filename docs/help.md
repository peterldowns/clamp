# Help and version output

`clamp.App` holds what the command types can't say. Only `name` and `version`
are required.

```blood
let app = clamp.App {
    name: "ship",
    version: "1.4.0",
    commit: "a1b2c3d",
    docs_url: "https://example.com/ship",
    help_on_empty: true,
    command_groups: [
        clamp.CommandGroup { title: "Release", commands: ["deploy"] },
        clamp.CommandGroup { title: "Observe", commands: ["logs"] },
        clamp.CommandGroup { title: "Danger zone", parent: "logs", commands: ["prune"] },
    ],
    examples: [
        clamp.Example { invocation: "ship deploy build-42", description: "Deploy to staging." },
        clamp.Example { command: "logs show", invocation: "ship logs show api" },
    ],
}
```

With the commands from [Commands and arguments](commands.md) and one
[guide](guides.md), root help looks like this:

```console
$ ship
Docs: https://example.com/ship
Version: 1.4.0+commit.a1b2c3d

Deploy and inspect services.

Usage: ship <COMMAND>

Release:
  deploy      Ship a build to an environment.

Observe:
  logs, log   Work with service logs.

Commands:
  backup      Save a copy of a service's data.
  completion  Generate a shell completion script.
  guide       Read the offline guides.

Options:
  -h, --help     Print help
  -V, --version  Print version

Examples:
  ship deploy build-42
    Deploy to staging.

Shell completion: ship completion <bash|zsh|fish>
```

`ship help logs show` and `ship logs show --help` print the same page. The docs
link and version appear only on root help. With `help_on_empty: true`, running
the program with no arguments prints root help.

## Help tiers

`-h` is the short page. It leaves out arguments marked `short_help: false` and
shows one line for each of the others. `--help` shows everything except hidden
arguments and commands, and `--help-all` shows those too. A page that leaves
something out names the flag that shows more.

The `BackupArgs` struct in [Attributes](commands.md#attributes) puts options
under two headings and leaves `--level` out of `-h`:

```console
$ ship backup -h
Save a copy of a service's data.

Usage: ship backup [OPTIONS] <SERVICE>

Input:
      --config <FILE>  Settings to read.

Output:
      --out <DIR>  Where to write the backup. [default: .]

Arguments:
  <SERVICE>  The service to back up.

Options:
      --note <NOTE>  A note to store with the backup.
  -h, --help         Print help

Run 'ship backup --help' for the full reference.
```

`ship backup --help` adds this row under `Output`, and `ship backup --help-all`
also lists the hidden `--keep-temp`:

```console
      --level <LEVEL>  Compression level, from 1 to 9. [default: 6]
```

Sections appear in the order the struct first names them, before `Arguments` and
`Options`. `ship help backup` prints the `--help` page.

## Command headings

Each `CommandGroup` puts commands under a heading. Name them by their command
name or an alias. The headings follow your order, and commands keep the order of
the enum. If two groups name the same command, the first one gets it. Anything
you don't group stays under `Commands`.

To group the children of a subcommand, set `parent` to its path, such as
`"logs"`. Separate the parts of a longer path with spaces.

`App.command_groups` applies to commands. To give an argument its own heading,
use the `section` [attribute](commands.md#attributes).

clamp regroups the command rows that `std.cli` prints. If those rows don't match
your commands, it prints them ungrouped under `Commands`.

## Examples

An `Example` shows on one help page. Leave out `command` for root help, or set it
to the full path of a command, such as `"logs show"`. `description` is optional.
Examples work on `completion` and `guide` too.

An example or command group that names a command your program doesn't have is
left out of help without an error. To catch that after a rename, call
`clamp.stale_references` [from a test](testing.md#check-command-names).

## Version

`ship --version` prints `1.4.0+commit.a1b2c3d`. Without a `commit`, it prints
just the version. If the version already has build metadata, the commit is
added to it: `1.4.0+ci.commit.a1b2c3d`.

clamp doesn't look up the commit itself. Pass it in from your build. The
textsize example writes it into a generated entry point with
[build.sh](../examples/textsize/scripts/build.sh).

## Color

Help and errors use color when they print to a terminal. Setting `NO_COLOR`
to any non-empty value, or `TERM` to `dumb`, turns it off. Headings are bold,
including the ones from `section` and `command_groups`.
