use argh::{FromArgs, FromArgValue};
/// Measure text.
#[derive(FromArgs)]
struct Cli { #[argh(subcommand)] cmd: Cmd }
#[derive(FromArgValue)]
enum Format { Text, Json }
#[derive(FromArgs)]
#[argh(subcommand)]
enum Cmd { Bytes(Bytes), Words(Words), Stats(Stats) }
/// Count UTF-8 bytes.
#[derive(FromArgs)]
#[argh(subcommand, name = "bytes")]
struct Bytes { /// text to measure
 #[argh(positional)] text: String }
/// Count words separated by whitespace.
#[derive(FromArgs)]
#[argh(subcommand, name = "words")]
struct Words { /// text to measure
 #[argh(positional)] text: String }
/// Show bytes, code points, and words together.
#[derive(FromArgs)]
#[argh(subcommand, name = "stats")]
struct Stats { /// output format
 #[argh(option, short = 'f', default = "Format::Text")] format: Format,
 /// text to measure
 #[argh(positional)] text: String }
fn main() {
    let c: Cli = argh::from_env();
    match c.cmd {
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

