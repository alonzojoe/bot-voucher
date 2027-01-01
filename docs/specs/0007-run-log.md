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
