# migrations

A small command-line program built on [clamp](../../README.md) that computes its
completion values. Pressing Tab offers the ID of each SQL migration in a
directory. An ID is a file's name without `.sql`.

The program prints what each command would change. It doesn't connect to a
database.

## Try it

From the repository root:

```sh
mkdir -p examples/migrations/bin
blood build migrations.main -o examples/migrations/bin/migrations
export PATH="$PWD/examples/migrations/bin:$PATH"
migrations completion --help
```

Follow the steps it prints for your shell. Then open a new shell with the same
`PATH`, go to an empty directory, and press Tab at the end of the last line:

```sh
mkdir -p sql
touch sql/0001_users.sql sql/0002_teams.sql
migrations -m sql ops mark-applied 0001_users 
```

It fills in `0002_teams`, the only migration not on the line yet.

## What to look at

- [ops.blood](ops.blood) keeps the arguments, action and completion of each
  command together. The completion functions read the rest of the command line to
  skip IDs already given. They offer nothing after `--all`, or for a second ID in
  `set-checksum`.
- [settings.blood](settings.blood) finds the directory from `--migrations`,
  `MIGRATIONS_DIR`, or a configuration file, and lists the IDs. Any problem on
  the way becomes an empty list of candidates.
- [main.blood](main.blood) connects the commands to the program. `Options` is a
  struct of its own so that completion can read it. `--migrations` completes directory names with
  the `complete: "dirs"` attribute.
- [main_tests.blood](main_tests.blood) presses Tab in memory with
  `clamp.complete_line`, using files that exist only in the test.
