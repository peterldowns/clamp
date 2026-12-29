# Guides

A guide is a short Markdown page that ships with your program. Readers open it
with `guide <topic>`, with no network connection. Use guides for explanations
that don't fit in `--help`.

## Add guides

Put them in `App.guides`. An empty list, the default, leaves the `guide` command
out.

```blood
guides: [
    clamp.GuideTopic {
        topic: "overview",
        summary: "Get started.",
        markdown: "# Getting started\n\nRun `ship deploy BUILD` to deploy to **staging**.\n",
    },
],
```

```console
$ ship guide list
ship guide topics (run ship guide <topic>, or ship guide --help):
  overview  Get started.
```

`ship guide` opens the topic named `overview`, or lists the topics if there isn't
one. `ship guide --help` shows that default and every topic, and shell completion
offers them. Topic names must be unique, and `list` is taken.

A topic that doesn't exist gets the same kind of error as any other bad value:

```console
$ ship guide overviw
error: invalid value 'overviw' for '[TOPIC]': expected one of: list, overview

Usage: ship guide [TOPIC]

For more information, try '--help'.
```

## Output

In a terminal, headings, emphasis, and other Markdown are styled. Piped or
redirected output is the original Markdown, so `ship guide overview > notes.md`
gives you a clean file. `NO_COLOR` and `TERM=dumb` also give plain Markdown.

To style Markdown elsewhere in your program, call
`clamp.render_guide(markdown, width, color)`.

## Load guides from files

`clamp.load_guides` reads a folder. It needs a `topics.yaml` that maps each topic
to a one-line summary, and a `<topic>.md` for each entry. The list keeps the
order of the YAML file. Topic names use lowercase letters, digits, and hyphens.

```yaml
overview: Get started.
deploying: Ship a build.
```

```blood
pub fn main() -> u8 needs { std.sys.Env, std.sys.Stdio, std.sys.Fs } {
    let guides = clamp.load_guides("guides") catch {
        err => {
            std.sys.Stdio.eprintln("error: ${err.path}: ${err.message}")
            return 2
        },
    }
    let app = clamp.App { name: "example", version: "1.0.0", guides }
    clamp.run<Command>(app, |_| { 0 })
}
```

This reads the files each time the program runs, and the path is relative to the
current directory. That suits a preview while you write. To ship one executable,
embed the pages when you build. The textsize example does this: its
[build.sh](../examples/textsize/scripts/build.sh) loads the folder with
`load_guides`, encodes it as JSON, and writes it into a generated entry point.
