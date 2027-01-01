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

## How it has held up

Tried by hand on the Mac, with iPhone Mirroring closed:

- A config with the start time "half past nine" was refused, with the form a start time takes.
- A run with a start time two minutes away ended at once, saying that iPhone Mirroring is not open. It did not wait first.

Tried by hand before the run looked for the phone first, and not since, because the wait now needs a phone that is there:

- A run with a start time 8 seconds away said it was waiting, waited the 8 seconds, and wrote both to the run log.
- A run with a start time one minute in the past took it to mean tomorrow. Control and C during the wait ended it with its line in the run log.

In the tests:

- A start time is read with or without seconds, and eight kinds of text that are not a time of day are refused.
- A time later today comes today, one that has passed comes tomorrow, and one that is right now comes tomorrow.
- A run waits 30 minutes for a start time half an hour away before its first pass, and its time limit counts from there.

Changed while building:

- The run looks for the phone before the wait, not after it as first decided. Tried by hand, a run with iPhone Mirroring closed waited for its start time and only then said the phone was not there. For a voucher at midnight that is too late to do anything about.
- How far off the start time is was said in minutes only, which gave 1439 minutes. It is said in hours and minutes now.
- The bot is handed its calendar along with the time, so the tests work out a start time on a fixed one.

What the code review changed:

- Each part of a start time has to be two digits. Read loosely, 07:5 was taken as 07:05, which would start a run 45 minutes before the 07:50 that was meant.
- The start time is worked out the moment the run is started. Worked out after the phone was got back, a start time a few seconds away could pass in the meantime and be taken to mean tomorrow.
- The wait is a minute at a time with the clock read again each time, and the run says when the start time has come. The time on that line shows a late start.

Known limits:

- A start time that is a number in the config, without its quotation marks, is refused with a general message that does not name the field.
- With the lid closed the Mac sleeps, and the run starts when it wakes. Nothing can watch from a sleeping Mac.
- On a day the clocks go forward, a start time in the hour that is skipped starts at the next time there is.

Not tried:

- The wait on a phone that is there, by hand. It is covered by the tests only.
- A wait of hours, or one with the phone dropping out in between.
