# Doctor

## Problem

A run needs four things to be right: iPhone Mirroring open, Screen Recording allowed, Accessibility allowed, and the phone past the connection screens. Today the user finds out one at a time, each from a command that fails.

## Solution

A doctor command checks all of them in one go.

- It prints one line for each check, marked ok or FAIL.
- A failed check is followed by what to do about it.
- It shows the size of the capture.
- It ends with an error when any check fails.

## Decisions

- Every check runs even after one has failed, so the user sees all the problems at once.
- The check on the phone is named for what the bot can really tell: that no connection screen is showing. It cannot prove the phone itself is showing.
- A capture that fails is reported as a failed check with the reason, not as a crash.
- The size is shown and not judged. What is big enough to read is not known until real Shopee captures exist.
- Doctor asks macOS whether Screen Recording is allowed without making it prompt. Taking the capture can still make macOS prompt the first time.

## Tests

Through the recorded phone:

- A connection screen fails the check and the advice names the screen.
- Anything else passes it.
- The size of the capture is shown.
- A phone whose capture fails gives a failed check with the reason.

The checks on iPhone Mirroring being open and on the two permissions ask macOS, so they are checked by hand.

## How it has held up

On 29 December 2026, on the real Mac:

- With iPhone Mirroring open and stuck on iPhone Not Found, the three macOS checks passed, the connection check failed and named the screen, the size was shown, and the command ended with an error.
- With iPhone Mirroring closed, the open check and the connection check both failed with the advice to open it, the two permission checks still ran, and no size was shown.
- A failed permission check was not seen, because both permissions were already allowed.
- A run with every check passing was not seen, because the phone was out of reach.

## What the review changed

- The size was printed with an ok in front, which judged it. It is now a plain line.
- A capture that failed was reported as a failed connection check, as if a connection screen were showing. It now has its own name, the phone could be looked at, and says that nothing was captured.
- A minimised window, or one on another desktop, also counts as not open. The advice now says so.
- When Screen Recording is not allowed, taking the capture can make macOS prompt. That path has still not been seen.

## Not in this change

Fixing anything by itself. Judging the size of the capture. Checking the config file.
