use usage_rs::{Args, Cli, Subcommands, ValueEnum};
/// Measure text.
#[derive(Cli)]
#[usage(bin = "textsize", version = "0.1.0")]
struct App { #[usage(subcommand)] cmd: Cmd }
#[derive(Clone, Copy, ValueEnum)]
enum Format { Text, Json }
#[derive(Args)]
struct Operand { /// Text to measure
 text: String }
#[derive(Args)]
struct StatsArgs {
    /// Output format
    #[usage(short, long, value_enum, default = "text")] format: Format,
    /// Text to measure
    text: String }
#[derive(Subcommands)]
enum Cmd {
    /// Count UTF-8 bytes.
    Bytes(Operand),
    /// Count words separated by whitespace.
    Words(Operand),
    /// Show bytes, code points, and words together.
    Stats(StatsArgs),
}
fn main() {
    match App::parse().cmd {
        Cmd::Bytes(a) => println!("{}", a.text.len()),
        Cmd::Words(a) => println!("{}", a.text.split_whitespace().count()),
        Cmd::Stats(a) => stats(&a.text, matches!(a.format, Format::Json)),
    }
}

#[derive(serde::Serialize)]
struct Counts { bytes: usize, code_points: usize, words: usize }
fn stats(t: &str, json: bool) {
    let c = Counts { bytes: t.len(), code_points: t.chars().count(), words: t.split_whitespace().count() };
    if json { println!("{}", serde_json::to_string(&c).unwrap()) }
    else { println!("Bytes: {}
Code points: {}
Words: {}", c.bytes, c.code_points, c.words) }
}

