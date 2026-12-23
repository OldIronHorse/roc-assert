# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding

import cli.Stdout
import cli.IOErr

Assert := {}.{
    Mismatch : {
        case: Str,
        expected: Str,
        actual: Str,
    }

    Outcome : Try({ case: Str }, Mismatch )

    SuiteReport : {
        name: Str,
        passes: List({ case: Str }),
        failures: List(Mismatch),
    }

    equal : Str, a, a -> Outcome
        where [ a.is_eq : a, a -> Bool ]
    equal = |case, expected, actual|
        if actual == expected
            Ok({ case: case })
        else {
            Err({
                case,
                expected: Str.inspect(expected),
                actual:  Str.inspect(actual),
            })
        }

    true : Str, Bool -> Outcome
    true = |case, actual|
        equal(case, True, actual)

    false : Str, Bool -> Outcome
    false = |case, actual|
        equal(case, False, actual)

    suite : Str, ({} => List(Outcome)) -> ({}, => SuiteReport)
    suite = |name, cases|
        |{}| run!(name, cases)

    run_suites! : List({} => SuiteReport) => Try({}, [Interrupted, StdoutErr(IOErr), Exit(I32)])
    run_suites! = |suites| {
        var $failures = 0
        for s in suites {
            { name, failures, passes } = s({})
            failures_len = failures.len()
            _ = Stdout.line!("\nSuite: ${name}")?
            _ = Stdout.line!("Ran ${passes.len().plus(failures_len).to_str()} tests:")?
            _ = Stdout.line!("    ${passes.len().to_str()} passed")?
            _ = Stdout.line!("    ${failures_len.to_str()} failed\n")?
            _ = failures.for_each!(|r| {
                    { case, expected, actual } = r
                    _ = Stdout.line!("FAILED ${name}:${case}")
                    _ = Stdout.line!("    expected: ${expected}")
                    _ = Stdout.line!("    actual  : ${actual}")
                }
            )
            $failures = $failures + failures_len
        }
        if $failures == 0
            Ok({})
        else
            Err(Exit($failures.to_i32_try().ok_or(I32.highest)))
    }
}

run! : Str, ({} => List(Outcome)) => SuiteReport
run! = |name, cases| {
    results = cases({})
    {
        name,
        failures: results.keep_errs(|r| r),
        passes: results.keep_oks(|r| r),
    }
}
