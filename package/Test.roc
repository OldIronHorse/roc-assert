# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding

app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
}

import cli.Stdout
import Assert!

main! = |_| {
    Assert!.run_suites!([
        Assert!.suite("very simple", very_simple),
    ], Stdout.line!)
}

very_simple = |{}|
    [
        Assert!.equal(
            "always true",
            50,
            40.plus(10)
        ),
        Assert!.equal(
            "also true",
            "A",
            "A"
        ),
    ]
