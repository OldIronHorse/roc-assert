# SPDX-License-Identifier: UPL-1.0
# Copyright (c) 2026 Simon Redding


Assert := {}.{
    equal : a, a -> Bool
        where [ a.is_eq : a, a -> Bool ]
    equal = |expected, actual|
        if actual == expected
            True
        else {
            dbg { expected, actual }
            False
        }

    true : Bool -> Bool
    true = |actual|
        equal(True, actual)

    false : Bool -> Bool
    false = |actual|
        equal(False, actual)
}
