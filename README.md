# Bot Voucher

A bot for macOS that watches one item in a Shopee cart and claims a voucher for it the moment Shopee offers one.

It works through iPhone Mirroring. The bot looks at the mirrored phone on the Mac, reads the screen, and taps the way a person would. Nothing is installed on the phone.

## How it works

The user names a target item that is already in the cart and a target voucher by its text, such as `₱100 off`. The bot then opens the target item from the cart, looks for the target voucher, goes back, and tries again about every 30 seconds. When the voucher shows, the bot claims it and alerts the user.

The words used here are defined in [GLOSSARY.md](GLOSSARY.md).

## What it will not do

- Type a PIN, a password or a code. The user always does that.
- Get past a verification screen. The bot stops and alerts the user.

## Needs

- A Mac on macOS 15 or later and an iPhone on iOS 18 or later, both on one Apple Account
- iPhone Mirroring connected
- Screen Recording and Accessibility allowed for the terminal

## Commands

Build once with `swift build`, then run a command with `swift run bot-voucher <command>`.

| Command | What it does |
| --- | --- |
| `doctor` | Checks everything a run needs, and says how to fix what is wrong. |
| `capture [file]` | Saves a capture of the phone, to `capture.png` unless a file is named. |
| `inspect [file]` | Prints the text the bot reads and where it is, on the phone or in a saved capture. |
| `tap <x> <y>` | Sends a tap to a point in the mirroring window. |
| `connect` | Gets the phone back when iPhone Mirroring shows a connection screen. |
| `redact <capture> <saved> ...` | Saves a copy of a capture with words or areas covered in black. |

A run that watches for the target voucher is not built yet.

### Doctor

Run this first when something does not work. It checks that iPhone Mirroring is open, that Screen Recording and Accessibility are allowed, and that no connection screen is showing. It also shows the size of the capture.

```
ok    iPhone Mirroring is open
ok    Screen Recording is allowed
ok    Accessibility is allowed
FAIL  No connection screen is showing
      iPhone Mirroring shows iPhone Not Found. Run the connect command, or bring the phone near and lock it.
      The capture is 318 by 701 pixels.
```

Every check runs even when one fails, and the command ends with an error if any did. The last check can only say that no connection screen is in the way. It cannot prove the phone itself is showing. When nothing could be captured, that check says so instead, and no size is shown. The size is only shown, never judged.

### Tap

Both numbers are fractions of the mirroring window from 0 to 1, measured from its top left, so the margin around the phone counts. The tap uses the real mouse pointer, so the pointer moves. Take a capture afterwards to see whether it landed.

### Connect

iPhone Mirroring drops the phone now and then and shows a connection screen instead. Connect reads that screen and acts on it.

- On Timed Out it taps Connect.
- On iPhone Not Found it taps Try Again.
- On iPhone Camera in Use, or while the window is still empty, it waits and looks again.

After three tries it gives up and says which screen it was stuck on. When it ends well it prints what the window reads. It only knows the connection screens, so check that what it prints is the phone. It only taps, so a Mac password or Touch ID prompt is left to the user.

### Redact

Captures are kept in this repo as test fixtures, so anything personal on them has to be covered first.

```sh
swift run bot-voucher redact capture.png covered.png --words "some text" --area 0.1,0.2,0.5,0.1
```

- `--words` covers every piece of text that contains those words.
- `--area` covers an area by its place, as `x,y,width,height` in fractions of the capture from the top left.
- Both can be given more than once.

It fails and saves nothing when the words are not on the capture, and it never changes the capture itself.

## The config file

A run will read what to watch for from a JSON file. The two targets are required, and the other two can be left out.

```json
{
  "targetItem": "Wireless Earbuds",
  "targetVoucher": "₱100 off",
  "secondsBetweenPasses": 30,
  "timeLimitMinutes": 120
}
```

- `targetItem` is part of the product name of the item in the cart.
- `targetVoucher` is the text of the voucher to wait for.
- `secondsBetweenPasses` is the pace, 30 unless set.
- `timeLimitMinutes` is how long a run may last, 120 unless set.

## Tests

`swift test` runs the tests. They read saved captures through a recorded phone, so no phone is needed.

## Plans

Each feature starts with a plan in [docs/specs](docs/specs). The first is [claiming a target voucher](docs/specs/0001-claim-voucher.md).

## A warning

Shopee treats bots as against its terms, and an account that uses one can be limited or suspended. Use it on your own account and at your own risk.
