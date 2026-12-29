# Output formats

The stats command prints a labeled text report by default. Use `--format json`
to get an object with numeric `bytes`, `code_points`, and `words` fields.

```console
textsize stats --format json 'café 🩸'
{"bytes":10,"code_points":6,"words":2}
```
