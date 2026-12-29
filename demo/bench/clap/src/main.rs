use clap::{CommandFactory, Parser, Subcommand, ValueEnum};
/// Measure text.
#[derive(Parser)]
#[command(name = "textsize", version)]
struct Cli { #[command(subcommand)] cmd: Cmd }
#[derive(Clone, Copy, ValueEnum)]
enum Format { Text, Json }
#[derive(Subcommand)]
enum Cmd {
    /// Count UTF-8 bytes.
    Bytes { text: String },
    /// Count words separated by whitespace.
    Words { text: String },
    /// Show bytes, code points, and words together.
    Stats { #[arg(short, long, value_enum, default_value = "text")] format: Format, text: String },
    /// Generate a shell completion script.
    Completion { shell: clap_complete::Shell },
}
fn main() {
    match Cli::parse().cmd {
        Cmd::Bytes { text } => println!("{}", text.len()),
        Cmd::Words { text } => println!("{}", text.split_whitespace().count()),
        Cmd::Stats { format, text } => stats(&text, matches!(format, Format::Json)),
        Cmd::Completion { shell } => clap_complete::generate(shell, &mut Cli::command(), "textsize", &mut std::io::stdout()),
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

