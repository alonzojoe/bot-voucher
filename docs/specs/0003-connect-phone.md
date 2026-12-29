# Connect the phone

## Problem

iPhone Mirroring drops the phone from time to time and shows one of its own screens instead: Timed Out, iPhone Not Found, or iPhone Camera in Use. Nothing brings the phone back, so a run would be looking at a screen that is not Shopee, and the user would have to notice and click by hand.

## Solution

A connect command gets the phone back, and a run will use the same step.

- On Timed Out it taps Connect. On iPhone Not Found it taps Try Again.
- On iPhone Camera in Use, and when there is nothing to read yet, it waits and looks again.
- After three tries it gives up and says that iPhone Mirroring is not available, with the screen it was stuck on.

## Decisions

- A connection screen is known by its title, read from a capture. Three are known so far, all seen on the real window. A new one has to be added by its title when it shows up.
- A capture with nothing to read is not a connected phone. iPhone Mirroring shows an empty window for a few seconds while it connects.
- The button is tapped where its text was read, not at a fixed place.
- The bot is handed its waiting, so tests take no time. The real wait between tries is 8 seconds, a guess until a real reconnect has been timed.
- The bot only taps. A Mac password or Touch ID prompt is left to the user.

## Tests

Through the recorded phone, with waiting handed in:

- Timed Out, then the phone: one tap on Connect.
- iPhone Not Found, then the phone: one tap on Try Again.
- The phone already showing: no tap and no wait.
- Nothing to read, then the phone: no tap, one wait.
- iPhone Camera in Use, then the phone: no tap, one wait.
- A screen that never changes: three tries, then it gives up.

The Timed Out and iPhone Not Found captures are real. No capture of the phone itself, of Camera in Use or of the empty window exists yet, so those three are drawn stand-ins. The Camera in Use title is written from memory of the real screen and has not been matched against a capture.

## How it has held up

On 29 December 2026, with the real window stuck on iPhone Not Found because the phone was out of reach:

- Connect read the screen, tried three times with 8 seconds between tries, and gave up after 27 seconds with the reason that it was stuck on iPhone Not Found.
- Whether each tap on Try Again landed could not be told apart from a missed tap, because the screen comes back the same either way.
- A reconnect that succeeds has not been seen yet, so the 8 second wait is still a guess.

## Known limits

- Connect only knows the connection screens. Any other screen with text on it, such as one it has never seen or a password prompt, counts as no connection screen, and connect returns. So the command prints what the window reads, and a run still has to recognise the screen it needs.
- A phone screen with no text on it at all looks like the empty window, and connect gives up on it.
- A phone screen with a line that reads exactly like a connection screen's title would be taken for that screen.

## Not in this change

Reconnecting inside a run, which comes with the run. Opening iPhone Mirroring when it is closed. Unlocking the phone.
