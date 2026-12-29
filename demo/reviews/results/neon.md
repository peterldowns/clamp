# google/gemini-4-neon

## Commands it ran

```sh
textsize --help
```

```sh
textsize stats --help
echo "---"
textsize guide --help
echo "---"
textsize completion --help
```

```sh
textsize stats --format json "naïve café 🩸"
echo "---"
textsize bytes --help
echo "---"
textsize words --help
```

```sh
textsize guide
echo "=== overview ==="
textsize guide overview
echo "=== measurements ==="
textsize guide measurements
echo "=== output ==="
textsize guide output
```

```sh
textsize guide list
echo "=== stats default ==="
textsize stats "naïve café 🩸"
echo "=== completion zsh ==="
textsize completion zsh
```

```sh
textsize; echo "exit=$?"
echo "=== unknown subcommand ==="
textsize count "hello"; echo "exit=$?"
echo "=== missing arg to stats ==="
textsize stats; echo "exit=$?"
echo "=== invalid format value ==="
textsize stats --format yaml "hello"; echo "exit=$?"
echo "=== unknown flag ==="
textsize stats --json "hello"; echo "exit=$?"
echo "=== invalid completion shell ==="
textsize completion powershell; echo "exit=$?"
echo "=== invalid guide topic ==="
textsize guide completion; echo "exit=$?"
echo "=== text starting with dash ==="
textsize stats "-hello"; echo "exit=$?"
echo "=== text starting with dash using -- ==="
textsize stats -- "-hello"; echo "exit=$?"
```

```sh
textsize stat "hello"; echo "exit=$?"
echo "=== help subcommand ==="
textsize help; echo "exit=$?"
echo "=== unquoted words ==="
textsize stats naïve café 🩸; echo "exit=$?"
echo "=== stdin ==="
printf "hello" | textsize stats; echo "exit=$?"
echo "=== dash arg ==="
printf "hello" | textsize stats -; echo "exit=$?"
echo "=== completion zsh --help ==="
textsize completion zsh --help; echo "exit=$?"
echo "=== completion with no args ==="
textsize completion; echo "exit=$?"
echo "=== --version ==="
textsize --version; echo "exit=$?"
echo "=== -h vs --help ==="
textsize -h; echo "exit=$?"
```

```sh
textsize bytes "naïve café 🩸"
echo "=== words ==="
textsize words "naïve café 🩸"
echo "=== flag after positional ==="
textsize stats "naïve café 🩸" --format json
echo "=== completion bash ==="
textsize completion bash
echo "=== completion fish ==="
textsize completion fish
echo "=== help stats ==="
textsize help stats
echo "=== __complete zsh ==="
textsize __complete zsh
```

```sh
textsize --help >/dev/null 2>err.txt; echo "help stderr size: $(wc -c < err.txt)"
textsize stats >/dev/null 2>err.txt; echo "error stderr size: $(wc -c < err.txt)"
rm -f err.txt
```

## Review

### Tasks

#### 1. Machine-readable counts for `naïve café 🩸`
```sh
textsize stats --format json "naïve café 🩸"
```
Output:
```json
{"bytes":17,"code_points":12,"words":3}
```

#### 2. Definitions of "code point" and "word"
Found via `textsize guide measurements`:
- **Code points**: Unicode scalar values (`"count Unicode scalars. A combining mark is a separate code point."`).
- **Words**: Runs of non-whitespace characters separated by runs of Unicode whitespace (`"count runs of non-whitespace characters. Runs of Unicode whitespace separate words."`).

#### 3. Incorrect invocations and responses
All errors wrote to `stderr` and exited with status `2`:
- **No arguments (`textsize`)**:
  `error: 'textsize' requires a subcommand but one was not provided`, followed by `Usage: textsize <COMMAND>` and `For more information, try '--help'.`
- **Subcommand typo (`textsize stat "hello"`)**:
  `error: unrecognized subcommand 'stat'` with a helpful suggestion: `tip: a similar subcommand exists: 'stats'`.
- **Invalid option value (`textsize stats --format yaml "hello"`)**:
  `error: invalid value 'yaml' for '--format <FORMAT>': expected one of: text, json`.
- **Unknown flag (`textsize stats --json "hello"`)**:
  `error: unexpected argument '--json' found` with `tip: to pass '--json' as a value, use '-- --json'`.
- **Dash-prefixed text (`textsize stats "-hello"`)**:
  `error: unexpected argument '-e' found` with `tip: to pass '-e' as a value, use '-- -e'` (it parsed `-h` as the short help flag before failing on `-e`, making the tip misleading).
- **Invalid guide topic (`textsize guide completion`)**:
  `error: unknown guide topic 'completion'` and `Run 'textsize guide list' to see available topics.`
- **Invalid completion shell (`textsize completion powershell`)**:
  `error: expected 'completion <bash|zsh|fish>'` (no `Usage:` line or `--help` pointer).

#### 4. Setting up tab completion for zsh
`textsize --help` mentions `Shell completion: textsize completion <bash|zsh|fish>`, and `textsize completion zsh` outputs:
```zsh
#compdef textsize
# Dynamic Zsh completion for textsize
local clamp_rules
clamp_rules=$(command "$words[1]" __complete zsh 2>/dev/null) || { _files; return; }
eval "$clamp_rules"
```
However, **the program itself never explains how to install or activate this script**. Neither `textsize completion --help`, the generated script comments, nor `textsize guide` gives setup instructions. Because the output is a `#compdef` autoload file using top-level `local` and `$words[1]`, you must already know zsh conventions to save it as `_textsize` in a directory on `$fpath` before `compinit` (running `eval "$(textsize completion zsh)"` will not work properly).

---

### Discoverability Review

#### What works well
- **Standard, low-friction help hierarchy**: `-h`, `--help`, and `textsize help [subcommand]` all work consistently on `stdout` with exit code `0`. Subcommand help explicitly lists defaults and valid enum values (`[default: text] [possible values: text, json]` and `[possible values: list, overview, measurements, output]`), which makes machine-readable usage trivial for both humans and agents.
- **Built-in offline `guide`**: Exposing `textsize guide` directly in top-level `--help`—and having bare `textsize guide` print an overview pointing to `textsize guide list`—is a strong design choice. Domain semantics (UTF-8 vs. Unicode scalars vs. Unicode whitespace) and concrete JSON examples are discoverable in two commands without external docs.
- **Mostly helpful error recovery**: Exit code `2` on usage errors, stderr separation, typo suggestions (`stat` → `stats`), enumerated valid values on bad `--format`, and topic-list hints on bad `guide` topics let callers self-correct quickly. Flags are also accepted both before and after `<TEXT>`.

#### What is weak
- **Undocumented completion setup (especially zsh)**: `textsize completion --help` is a bare two-line usage message, there is no `guide` topic for completions, and the generated scripts contain no install comments. For zsh this is a real trap: `#compdef` files require `$fpath` + `compinit` rather than `eval`, and nothing in the binary tells you that.
- **Misleading completion behavior and unstated input model**: `textsize` only accepts a literal `<TEXT>` argument (piping stdin fails with `<TEXT>` missing, and `-` is measured as a 1-byte string), yet the dynamic completion rules (`textsize __complete zsh`) complete `<TEXT>` with `_files` for `bytes`, `words`, and `stats`—actively suggesting it accepts file paths.
- **Rough edges and inconsistencies**:
  - `completion` has noticeably rougher error handling than the rest of the CLI (`textsize completion zsh --help` errors out instead of showing help, and invalid arguments omit `Usage:` / `--help` hints).
  - Running `textsize` with no arguments omits the command list, requiring an extra `--help` call.
  - Passing a dash-prefixed string like `"-hello"` gives a confusing clustered-short-flag error (`unexpected argument '-e'`, `use '-- -e'`).
  - There is no standalone `codepoints` subcommand (unlike `bytes` and `words`), and only `stats` supports `--format`.

RATING: 7/10
BEST: The built-in `guide` subcommand combined with explicit defaults and possible values in `--help` makes core usage and semantics immediately clear.
WORST: Shell completion provides zero installation instructions—leaving zsh users with an undocumented `#compdef` autoload snippet—and falsely completes literal `<TEXT>` arguments as files.
SUMMARY: Measures literal string arguments; use `stats --format json` for counts, `guide` for definitions.
