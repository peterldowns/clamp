# Output formats

The stats command prints a labeled text report by default. Use `--format json`
to get an object with numeric `bytes`, `code_points`, and `words` fields.

```console
textsize stats --format json 'café 🩸'
{"bytes":10,"code_points":6,"words":2}
```

## Logs

Log lines go to standard error, so they never mix with the result. Only warnings
and errors show by default. Use `--log-level` to show more and `--log-format
json` to get one JSON object per line. Both work with every command.

```console
textsize --log-level info words 'one two'
2026-12-29T19:49:22.268229Z INFO  measured text words=2
2
```
