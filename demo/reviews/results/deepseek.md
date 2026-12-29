# deepseek/deepseek-v4-pro-0813

## Commands it ran

```sh
textsize; echo "---exit:$?---"
```

```sh
textsize --help; echo "---exit:$?---"
```

```sh
textsize -h; echo "---exit:$?---"
```

```sh
textsize stats --help; echo "---exit:$?---"
```

```sh
textsize bytes --help; echo "---exit:$?---"
```

```sh
textsize words --help; echo "---exit:$?---"
```

```sh
textsize guide --help; echo "---exit:$?---"
```

```sh
textsize completion --help; echo "---exit:$?---"
```

```sh
textsize stats --format json 'naïve café 🩸'; echo "---exit:$?---"
```

```sh
textsize stats 'naïve café 🩸'; echo "---exit:$?---"
```

```sh
textsize guide list; echo "---exit:$?---"
```

```sh
textsize guide measurements; echo "---exit:$?---"
```

```sh
textsize guide overview; echo "---exit:$?---"
```

```sh
textsize guide output; echo "---exit:$?---"
```

```sh
textsize stats --format json $'e\u0301'; echo "---exit:$?---"
```

```sh
textsize bytes 'é'; textsize bytes $'e\u0301'; textsize stats --format json 'é'; textsize stats --format json $'e\u0301'; echo done
```

```sh
textsize stats --format json "$(printf 'e\314\201')"; echo "---exit:$?---"
```

```sh
textsize stats --format json "$(printf 'e\314\201')"; textsize stats "$(printf 'e\314\201')"; textsize guide measurements | sed -n '1,20p'
```

```sh
textsize stats; echo "---exit:$?---"
```

```sh
textsize stats --format yaml 'hello'; echo "---exit:$?---"
```

```sh
textsize count 'hello'; echo "---exit:$?---"
```

```sh
textsize bytes; echo "---exit:$?---"
```

```sh
textsize completion; echo "---exit:$?---"
```

```sh
textsize --frobnicate; echo "---exit:$?---"
```

```sh
textsize completion zsh | head -40; echo "---exit:${PIPESTATUS[0]}---"
```

```sh
textsize completion zsh | wc -l
```

```sh
textsize stats --format; echo "---exit:$?---"
```

```sh
textsize guide; echo "---exit:$?---"
```

```sh
textsize guide nope; echo "---exit:$?---"
```

```sh
textsize --version; echo "---exit:$?---"; textsize version; echo "---exit2:$?---"
```

```sh
textsize stats -f json 'hello'; echo "---exit:$?---"; textsize stats --format=json 'hello'; echo "---exit2:$?---"
```

```sh
textsize stats naive cafe; echo "---exit:$?---"
```

```sh
textsize stats 'naive cafe'; echo "---exit:$?---"
```

```sh
textsize completion --help; echo done
```

## Review

## What I ran and found

**1. One machine-readable result**
```
$ textsize stats --format json 'naïve café 🩸'
{"bytes":17,"code_points":12,"words":3}
```
The `--format json` flag wasn't visible from the top-level `--help`; I had to run `textsize stats --help` to learn it exists.

**2. Longer documentation and one exact definition**
`textsize guide list` then `textsize guide measurements` gave the definitions. I learned that **code points** count Unicode scalars, with a combining mark counted separately. I verified this:
```
$ textsize stats --format json 'é'                      → {"bytes":2,"code_points":1,"words":1}
$ textsize stats --format json "$(printf 'e\314\201')"  → {"bytes":3,"code_points":2,"words":1}
```
Same visual glyph, different code-point count.

**3. Incorrect runs and recovery**
- `textsize` → `error: 'textsize' requires a subcommand…` + usage + "try '--help'". Led me to the right commands.
- `textsize stats` → missing `<TEXT>` + usage.
- `textsize stats --format yaml 'hello'` → invalid value with allowed list `text, json` + usage.
- `textsize count 'hello'` → unrecognized subcommand + usage.
- `textsize --frobnicate` → unexpected argument + usage.
- `textsize completion` → `error: expected 'completion <bash|zsh|fish>'` — no usage block or `--help` pointer, unlike every other error.

Most errors name the exact problem and show usage; they genuinely get you to a correct command. The bare `completion` error is the one terse exception.

**4. Zsh completion setup (not installed)**
From `textsize completion --help` and the generated script header:
```
mkdir -p ~/.zfunc
textsize completion zsh > ~/.zfunc/_textsize
# Add to ~/.zshrc, with fpath before any compinit call already there:
fpath=(~/.zfunc $fpath)
autoload -Uz compinit && compinit
```
I only piped the script to `head`/`wc`; I wrote no files.

## Review of the CLI (interface only, not the measuring features)

**Good**
- Subcommand `--help` is thorough: usage, argument meaning, allowed values, defaults, and even full shell-completion install instructions.
- Most errors state the exact fault, show the relevant usage, and say "try '--help'", so recovery is quick.
- `textsize guide` with no topic defaults to the overview, and `textsize guide list` enumerates topics clearly.

**Weak**
- Discoverability is uneven. The top-level help tells you commands exist but not that `stats` has a JSON mode or that `guide` has a topic list — both key entry points required an extra `--help`/`list` step to find.
- Error style is inconsistent: the bare `completion` error drops the usage and help suggestion that every other error provides.
- Text is a single positional argument, so unquoted `textsize stats naive cafe` fails with "unexpected argument 'cafe'"; recoverable, but not obvious until you hit it.

STRUGGLED: needed `textsize stats --help` to discover `--format json`; needed `textsize guide --help` before `guide list` to find the topic list; a `$'e\u0301'` verification misled me because the shell didn't expand `\u`, so I had to redo it with `printf '\314\201'`
WORST: The richest features (JSON output, longer docs) are hidden one level deep and only become visible after probing each subcommand's help.
BEST: Subcommand `--help` and most errors name the exact problem, allowed values, defaults, and next step, making recovery straightforward.
SUMMARY: Use `textsize stats --format json '…'`; docs via `guide list`, completion setup via `completion --help`.
