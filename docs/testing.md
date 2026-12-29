# Testing your CLI

`clamp.run` reads arguments and writes output through Blood's services. A test
can replace those services and run the whole program in memory, with no built
binary.

Put the `clamp.run` call in a function that both `main` and the tests can use:

```blood
pub fn main() -> u8 needs { std.sys.Env, std.sys.Stdio } fails { std.sys.IoError } {
    run()?
}
```

Then push arguments, call it, and check the exit code and output:

```blood
test "deploy goes to staging by default" {
    provide { std.sys.Env.Test, std.sys.Stdio.Capture } {
        for arg in ["deploy", "build-42"] {
            std.sys.Env.Test.push_arg(arg)
        }
        assert run()? == 0
        assert std.sys.Stdio.Capture.stdout_text()?.contains("staging")
        assert std.sys.Stdio.Capture.stderr_text()? == ""
    }
}
```

To run the program more than once in a test, call `std.sys.Env.Test.clear_args()`
and `std.sys.Stdio.Capture.clear_stdout()` in between. To check colored output,
call `std.sys.Stdio.Capture.set_tty(true)`.

If `run` logs, [as in the textsize
example](commands.md#set-up-services-from-the-options), add `std.sys.Clock.Fixed`
to the `provide` list and read the log lines with
`std.sys.Stdio.Capture.stderr_text()`. A function that only needs a logger can
run under `provide { std.Log.Null }`.

## Check command names

`App.examples` and `App.command_groups` name commands as text, so the compiler
can't tell when a rename leaves one behind. `clamp.stale_references` lists every
command path in them that your program doesn't have. Put the `clamp.App` in a
function of its own and compare the list with nothing:

```blood
test "examples and command groups name real commands" {
    let stale = clamp.stale_references<Command>(app())
    std.r#test.assert_eq_str("stale references", std.text.join(stale, "\n"), "")
}
```

If `Hello` becomes `Welcome` and an example keeps `command: "hello"`, the test
fails with this message:

```text
example "greet hello --style loud Ada": no command 'hello'
```

For a group, the message gives its title: `command group "People": no command
'hello'`. Aliases and `completion` count as commands, and so does `guide` when
the app has guides. The function checks `command`, `commands`, and `parent`. It
doesn't read the text of `invocation`.

## Check computed values

`clamp.complete_line` returns what Tab would offer at the end of a command line,
using the functions you [register](completion.md#compute-values-in-your-code).
End the line with a space to complete a new word:

```blood
test "deploy offers the builds in the store" {
    provide { std.sys.Env.Test, std.sys.MemFs } {
        std.sys.Fs.make_dir_all("store")?
        std.sys.write_text("store/build-42", "")?
        let found = clamp.complete_line<Invocation>(app(), "ship --store store deploy ", completions) ?? []
        assert found.len() == 1
        assert found[0].value == "build-42"
    }
}
```

It returns `.None` when no function is registered for the last word, such as a
command or the name of an option.

Commands and options are registered by name, so the compiler can't tell when a
rename leaves one behind. `clamp.stale_completions` lists the names that your
program doesn't have:

```blood
test "completions name real commands and options" {
    provide { std.sys.MemFs } {
        assert clamp.stale_completions<Invocation>(app(), completions).is_empty()
    }
}
```

## More examples

The [textsize tests](../examples/textsize/main_tests.blood),
[migrations tests](../examples/migrations/main_tests.blood), and
[clamp's own tests](../clamp/main_tests.blood) have more examples.
