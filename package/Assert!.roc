# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding


Assert! := {}.{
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

    run_suites! : List({} => SuiteReport), (Str => Try({}, _)) =>
        Try({}, [Exit(I32)])
    run_suites! = |suites, print| {
        var $failures = 0
        for s in suites {
            { name, failures, passes } = s({})
            failures_len = failures.len()
            _ = print("\nSuite: ${name}")?
            _ = print("Ran ${passes.len().plus(failures_len).to_str()} tests:")?
            _ = print("    ${passes.len().to_str()} passed")?
            _ = print("    ${failures_len.to_str()} failed\n")?
            _ = failures.for_each!(|r| {
                    { case, expected, actual } = r
                    _ = print("FAILED ${name}:${case}")
                    _ = print("    expected: ${expected}")
                    _ = print("    actual  : ${actual}")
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
