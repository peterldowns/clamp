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

The [textsize tests](../examples/textsize/main_tests.blood) and
[clamp's own tests](../clamp/main_tests.blood) have more examples.
