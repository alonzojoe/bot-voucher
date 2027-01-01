# Run log

Ticket: GitHub issue 17, part of the spec in issue 13.

## Problem

What a run did is only printed in the terminal. Once the window is closed it is gone, and a run started in the background prints nothing the user sees at all. After a night of watching, the user cannot tell when each target item was checked, what its page showed, or why the run stopped.

## Solution

A run log, a plain text file. Every line the bot says is added to it with the date and time in front. Lines are only ever added, so earlier runs stay in the file.

A run writes its start, every pass, every match and its stop. The connect command writes each try and how it ended.

## Decisions

- The file is named in the config as the run log, and is `bot-voucher.log` in the current folder unless set. The connect command takes no config, so it always uses that name.
- A line is the date and time, two spaces, and what happened. The time is the Mac's local time.
- A run that cannot write its first line does not start, and says why. A later line that cannot be written is let go, so that a full disk does not end a run that is watching.
- Connect gains a way to say what it does, the same way a run has one. The run log is one listener and the terminal another.
- Git ignores log files, since a run log says what the user shops for.

## Tests

The run log is tested through real files in a temporary folder, with the date and the time zone handed in. What connect says is tested through the recorded phone.

## Not in this change

- Limiting the size of the run log, or starting a new file each day.
- A command to read the run log.

## How it has held up

Tried by hand on the Mac, with iPhone Mirroring closed:

- A run wrote its start to the run log, and then its stop with the reason that iPhone Mirroring is not open.
- A second run added two more lines under the first two.

In the tests:

- A line is written with the date and time handed in, and a second line is added under the first.
- Connect says each try, whether it tapped a button or waited, and how it ended. It says nothing when no connection screen was showing.
- A run says how the phone was got back, both for a connection screen at its start and for one that drops in later.

Changed while building:

- A pass hands what connect says on to the run, so a reconnect in the middle of a run is in the run log too.
- The stand-in for Shopee in the tests used to let any tap send a connection screen away. Now only a tap on its button does, as on the real window.

Not tried:

- A run log that cannot be written in the middle of a run, as on a full disk. The line is let go without a word.
- The connect command writing its tries for real, since the window was closed and connect has nothing to say without a connection screen.

What the code review changed:

- The file is opened for adding only, so a run and the connect command writing at once cannot overwrite each other's lines.
- A file that does not end in a new line gets one before the next line is added.
- A run log that cannot be written is named in the error, with a word about its folder.
- A match is said before the alarm rings. Before, its line carried the time Return was pressed, and a run stopped while the alarm rang never wrote it.
- Stopping a run with Control and C writes a stop line.
- An alarm sound that does not start is written to the run log, and so are the result and the errors of connect.
- A path that starts with a tilde is read as the home folder.

Tried by hand after the review:

- A config that names a run log in a folder that is not there. The run did not start and named the file.
- A real run stopped with an interrupt 5 seconds in. The run log got its start, one try of connect on iPhone Not Found, and the line that the user stopped it.
