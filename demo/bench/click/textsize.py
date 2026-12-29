import json, click
def counts(t): return {"bytes": len(t.encode()), "code_points": len(t), "words": len(t.split())}
@click.group()
@click.version_option("0.1.0")
def cli(): """Measure text."""
@cli.command()
@click.argument("text")
def bytes(text):
    """Count UTF-8 bytes."""
    click.echo(counts(text)["bytes"])
@cli.command()
@click.argument("text")
def words(text):
    """Count words separated by whitespace."""
    click.echo(counts(text)["words"])
@cli.command()
@click.option("-f", "--format", type=click.Choice(["text", "json"]), default="text", help="Output format")
@click.argument("text")
def stats(format, text):
    """Show bytes, code points, and words together."""
    r = counts(text)
    click.echo(json.dumps(r, separators=(",", ":")) if format == "json" else "Bytes: {bytes}\nCode points: {code_points}\nWords: {words}".format(**r))
cli()
