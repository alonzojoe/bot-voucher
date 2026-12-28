# Claim a target voucher

## Problem

Shopee sometimes shows a voucher on a product page for a short time, and it is gone again before the user notices. To catch it the user has to sit on the phone, open the item from the cart, look for the voucher, go back and try again, for as long as it takes.

## Solution

A command on the Mac does the watching through iPhone Mirroring.

- The user names a target item that is already in the cart, and a target voucher by its text, in a config file.
- A run makes a pass about every 30 seconds: open the target item from the cart, look for the target voucher, go back.
- When the target voucher shows, the bot claims it, checks that Shopee shows it as claimed, alerts the user and ends the run.
- When something is wrong, the run stops with a reason: time is up, a verification screen, the target item is gone or sold out, the screen cannot be read, iPhone Mirroring is not available, or a macOS permission is missing.

The run ends at the claim. Checking out is the next plan.

## Decisions

- A Swift command-line package with no third-party dependencies. Capturing the screen, recognising text and sending clicks all ship with macOS.
- The phone is one small interface: take a capture, and tap a point. The real phone is the iPhone Mirroring window. A point is given as fractions of the phone's width and height from the top left, so it holds when the window is resized.
- A recorded phone plays saved captures in order and remembers taps. Tests use it to drive the bot, and the inspect command uses it to read a saved capture.
- The bot confirms each step by reading the next capture, not by trusting the tap.
- Text is matched without regard to case or spaces, and the peso sign is normalised first, because recognised text varies.
- The words that mark a voucher as claimed, an item as sold out and a screen as a verification screen are taken from real captures, not guessed.
- The config is a JSON file: the target item, the target voucher, the seconds between passes with a default of 30, and the time limit in minutes with a default of 120.
- The pace is fixed. Nothing is added to hide the bot from Shopee.
- The bot only taps. It never types, and it never opens checkout in this change.

## Tests

- Whole runs on saved captures through the recorded phone, checking the outcome and the taps: the voucher shows on the first pass, on a later pass, is already claimed, the claim tap does not take, a verification screen, the target item gone, sold out, three unreadable passes, and time up.
- Reading a capture through the recorded phone gives the text and where it is.
- A full config is read, defaults fill in the pace and time limit, and a config with no target item or no target voucher is refused.
- The real phone is checked by hand: a capture, a tap, and one real run.

## What is built so far

The capture, inspect and tap commands, the recorded phone, reading the text on a capture, and the config. The config is read from JSON text for now, and opening the file comes with the run. The run is not built yet, so none of the whole run tests exist. Telling Shopee's screens apart waits for real captures of the cart and the product page.

## How it has held up

On 28 December 2026, on macOS 26.6.2, with the phone not connected:

- The capture command saved the iPhone Mirroring window. It came out at 318 by 701 pixels, the size of the window in points, and that was enough to read its text.
- A tap sent to the Connect button on the Timed Out screen landed. The window moved on to its next screen. So a scripted click reaches iPhone Mirroring.
- Inspect read every line on both screens, with Connect at 0.50, 0.68, where the button is.
- With iPhone Mirroring closed, capture and tap both said it is not open and ended with an error.
- The messages for a missing permission were not seen, because both permissions were already allowed.
- Not proven yet: a tap on the mirrored phone itself, and reading Shopee's smaller text at this size. Both need the phone connected.
- The capture includes a margin around the phone, so a point is a fraction of the window, not of the phone's own screen.

## Not in this change

Checkout, the price, the payment and Place Order. More than one target item or target voucher. Getting past a verification screen. Starting runs on a schedule.
