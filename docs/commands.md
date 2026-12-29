# Commands and arguments

clamp reads your commands from types that derive `cli.Command`. The attributes
on this page belong to Blood's `std.cli`, so they work the same without clamp.

## Commands

Use a struct for a program with no subcommands. Use an enum for subcommands,
with an argument struct in each variant that takes arguments.

```blood
/// Deploy and inspect services.
@derive(cli.Command)
pub enum Command {
    /// Ship a build to an environment.
    Deploy(DeployArgs),
    /// Work with service logs.
    @cli.Command(alias: "log")
    Logs(LogsCommand),
    /// Save a copy of a service's data.
    Backup(BackupArgs),
}

@derive(cli.Command)
pub struct DeployArgs {
    /// Where to deploy.
    @cli.Command(short: "e", env: "DEPLOY_ENV", default: "staging")
    environment: Environment,
    /// Print the plan and stop.
    @cli.Command(short: "n")
    dry_run: bool,
    /// Add a label. Repeat it to add more.
    @cli.Command(short: "l", value_name: "KEY=VALUE")
    label: Vec<str>,
    /// Give up after this many seconds.
    timeout: Option<u32>,
    /// The build to ship.
    @cli.Command(positional: true)
    build: str,
}

@derive(Copy, cli.Value)
pub enum Environment { Staging, Production }
```

Names become kebab case, so `dry_run` is `--dry-run`. Doc comments become help
text; `help: "..."` does the same job. The type of a field decides how it parses:

- `bool` is a flag.
- `Option<T>` may be left out.
- `Vec<T>` may be repeated.
- An enum that derives `cli.Value` accepts only its variants. Help and
  completion list them.
- Any other field is required unless it has a `default`.

For nested commands, put another command enum in a variant. This gives
`ship logs show` and `ship logs prune`:

```blood
/// Work with service logs.
@derive(cli.Command)
pub enum LogsCommand {
    /// Print recent lines.
    Show(ServiceArgs),
    /// Delete old lines.
    Prune(ServiceArgs),
}
```

To run something when no subcommand is named, mark one variant with
`@cli.Command(root: true)`. The [textsize example](../examples/textsize/main.blood)
does this.

## Attributes

These are the common ones for the fields of an argument struct.
`blood show cli.internal.CommandAttrs` prints the full list with descriptions.

| Attribute | Effect |
| --- | --- |
| `positional: true` | Take the value by position instead of by name |
| `short: "e"` | Add a one-letter name |
| `alias: "log"` | Accept other names for an option or command |
| `default: "staging"` | Use this text when nothing was given |
| `env: "DEPLOY_ENV"` | Fall back to an environment variable, then to `default` |
| `value_name: "KEY=VALUE"` | Name the value in help |
| `count: true` | Count repeats, so `-vvv` gives 3 |
| `negatable: true` | Also accept `--no-<name>` |
| `delimiter: ","` | Split one value into several |
| `conflicts: "quiet"` | Refuse the option together with another field |
| `require: "config"` | Refuse the option without another field |
| `section: "Input"` | List the argument under its own heading |
| `short_help: false` | Leave it out of `-h`; `--help` still shows it |
| `hidden: true` | Leave it out of help and completion; `--help-all` still shows it |
| `complete: "files"` | Complete file names; also `"dirs"`, `"none"`, or a list of words |

A command, which is a variant of the enum, takes only `help`, `alias`, `hidden`,
and `root`. To put commands under headings, use
[command groups](help.md#command-headings).

This struct uses the attributes that shape help and completion:

```blood
@derive(cli.Command)
pub struct BackupArgs {
    /// The service to back up.
    @cli.Command(positional: true, complete: "api web worker")
    service: str,
    /// Settings to read.
    @cli.Command(section: "Input", value_name: "FILE", complete: "files")
    config: Option<str>,
    /// Where to write the backup.
    @cli.Command(section: "Output", value_name: "DIR", complete: "dirs", default: ".")
    out: str,
    /// Compression level, from 1 to 9.
    @cli.Command(section: "Output", short_help: false, default: "6")
    level: u8,
    /// A note to store with the backup.
    @cli.Command(complete: "none")
    note: Option<str>,
    /// Keep temporary files.
    @cli.Command(hidden: true)
    keep_temp: bool,
}
```

[Help tiers](help.md#help-tiers) shows the help it prints.
[Shell completion](completion.md#what-it-completes) covers the `complete` values.

`clamp.App` sets the program's `name` and `version`, so those two attributes on
the command type have no effect. `about` and `after_help` on the type do apply.

## Errors and exit codes

`clamp.run` returns the exit code from your `dispatch` function. A refused
command line prints to standard error and returns 2 without calling `dispatch`.
Help and version output return 0. A failed write returns 1.

A misspelled option or subcommand gets a tip when a similar name exists:

```console
$ ship depoly build-42
error: unrecognized subcommand 'depoly'

  tip: a similar subcommand exists: 'deploy'

Usage: ship <COMMAND>

For more information, try '--help'.
```

A misspelled value or guide topic gets the list of valid ones instead. A name
after `help` gets neither.
A program with a `root: true` command that takes a positional argument reads a
misspelled subcommand as that argument, so it gets no tip either.

## Reserved words

clamp handles `help`, `completion`, and `__complete` when they come first on the
command line. It handles `guide` too when the app has guides. To pass one of
these words as an argument, put `--` before it, as in `textsize -- help`. Don't
use them as names for your own top-level commands.
