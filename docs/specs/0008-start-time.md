# Start time

Ticket: GitHub issue 18, part of the spec in issue 13.

## Problem

Shopee puts out its vouchers at set times, such as midnight. A run has a time limit, so a run started at ten in the evening to be ready for midnight spends most of its two hours before anything can happen, and the user has to stay up to start it later.

## Solution

The config can name a start time, a time of day. A run then waits until that time comes and only then starts watching. Its time limit counts from there.

A start time that has already passed today means tomorrow.

## Decisions

- The start time is written in 24 hour form, as hours and minutes, with or without seconds, such as 23:59 or 23:59:30.
- Text that is not a time of day is refused when the config is read, not when the run gets to it.
- The next moment the time comes is worked out on the Mac's own calendar, which is handed in with the time so that a test can use a fixed one.
- A run with a start time waits before it looks for the phone. iPhone Mirroring can drop the phone during a long wait, and the run connects when it starts watching anyway.
- The wait is said once, with the time it ends. The Mac is kept awake through it, since the run command already does that for its whole length.
- A config without a start time starts at once, as before.

## Tests

The config is tested through JSON. The next moment is tested on a fixed calendar. A run with a start time is tested with the clock handed in, which shows how long it waited before its first look at the phone.

## Not in this change

- A countdown while waiting.
- A start on a date, or on some days of the week only.
- An end time in place of the time limit.
