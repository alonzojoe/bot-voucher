# Bot Voucher

A bot for macOS that watches items in a Shopee cart and rings an alarm the moment Shopee offers one at a price the user chose.

It works through iPhone Mirroring. The bot looks at the mirrored phone on the Mac, reads the screen, and taps the way a person would. Nothing is installed on the phone.

## How it works

Shopee puts a special voucher on a product for 59 minutes at a time. It has no claim button. Shopee applies it by itself, and the product page then shows a lower price marked After Voucher.

The user writes a watch list of target items that are already in the cart, each with the range its after-voucher price has to be in. The bot goes round the list, one item a minute. It finds the item in the cart, opens its product page, reads the price and the saving, and goes back. When the price is inside the range, that is a match. The Mac shows a notification and rings an alarm until the user presses Return, and the product page stays open on the phone.

The words used here are defined in [GLOSSARY.md](GLOSSARY.md).

## What it will not do

- Buy anything. It never taps Buy with Voucher, Add to Cart or Check Out, and it never taps the bottom bar where they sit.
- Type a PIN, a password or a code. The user always does that.
- Get past a verification screen. A screen the bot does not know is never tapped, and after three in a row the run stops and tells the user.

## Needs

- A Mac on macOS 15 or later and an iPhone on iOS 18 or later, both on one Apple Account
- iPhone Mirroring connected, with its window made larger through View, then Larger
- The Mac's sound turned on, for the alarm
- Screen Recording and Accessibility allowed for the terminal

## Commands

Build once with `swift build`, then run a command with `swift run bot-voucher <command>`.

| Command | What it does |
| --- | --- |
| `run <config>` | Watches the items in the config's watch list, and rings the alarm on every match. |
| `match <config> [file]` | Says whether the product page on the phone, or in a saved capture, is a match. |
| `doctor` | Checks everything a run needs, and says how to fix what is wrong. |
| `capture [file]` | Saves a capture of the phone, to `capture.png` unless a file is named. |
| `inspect [file]` | Prints the text the bot reads and where it is, on the phone or in a saved capture. |
| `tap <x> <y>` | Sends a tap to a point in the mirroring window. |
| `scroll <screens>` | Scrolls the phone by a number of screens, below zero to go back up. |
| `connect` | Gets the phone back when iPhone Mirroring shows a connection screen. |
| `redact <capture> <saved> ...` | Saves a copy of a capture with words or areas covered in black. |

### Run

```sh
cp config.example.json config.json
swift run bot-voucher run config.json
```

Open Shopee on the cart first. Every item checked prints a line with the time and what its page showed.

```
23:40:12  iPhone 17 Pro Max is no match: ₱81,821 after voucher, special voucher saving ₱1,669.
23:41:18  MacBook Air was not found within 10 screens of the top of the cart. Move it up, for example by adding it again.
```

- On a match the alarm rings on the Mac until Return is pressed. The target item is then left alone for an hour, so the same voucher does not ring twice, and the run carries on with the others.
- A match is only believed when two reads of the page a moment apart give the same amounts.
- The bot looks at most 10 screens down the cart for a target item. Keep target items near the top. Once an item is found, the run remembers its place.
- When iPhone Mirroring drops the phone, the run gets it back the way the connect command does.
- The Mac is kept awake for as long as the run lasts.

A run stops when its time limit is reached, when no target item was found in a whole round, when the phone showed something it could not read three times in a row, or when iPhone Mirroring could not get the phone back. It says why, in the terminal and in a notification. Control and C stops it at any time.

### The start time

A run can wait for a time of day before it starts watching, for a voucher that comes out at midnight. Name it in the config as `startTime`, in 24 hour form, with or without seconds, and with two digits for each part.

```json
"startTime": "23:59:30"
```

- A start time that has already passed today means tomorrow.
- The run looks for the phone first, so a phone that is not there is found when the run is started and not at the start time.
- It then says when it will start and how far off that is, and waits. The Mac is kept awake while it does.
- When the start time has come it says so. The time on that line in the run log shows whether the run started on time, which it will not have if the Mac's lid was closed.
- The time limit counts from the start time, not from when the command was typed.
- Text that is not a time of day, such as `25:00` or `7:5`, is refused when the config is read.

Without a start time a run starts at once.

### The run log

Everything a run says is also added to the run log, a plain text file, with the date and time in front. So is every try of the connect command. Lines are only ever added, so earlier runs stay in the file.

```
2027-01-01 20:18:53  The run started, watching iPhone 17 Pro Max, MacBook Air.
2027-01-01 20:19:02  iPhone 17 Pro Max is no match: ₱81,821 after voucher, special voucher saving ₱1,669.
2027-01-01 22:18:55  The run stopped. The time limit was reached.
```

The file is `bot-voucher.log` in the folder the command was started from, unless the config names another. The connect command reads no config, so it always writes to `bot-voucher.log`. Git ignores it, since it says what the user shops for.

A run that cannot write its first line does not start, and says which file it could not write. A match is written the moment it is found, before the alarm rings. Stopping a run with Control and C writes a line too.

### Match

Match reads one product page and says whether it is a match for its target item, which is the first one in the watch list that the page names. It rings the alarm on a match, so it is also the way to hear the alarm before a run.

```sh
swift run bot-voucher match config.json
```

### Doctor

Run this first when something does not work. It checks that iPhone Mirroring is open, that Screen Recording and Accessibility are allowed, that no connection screen is showing, that the capture is wide enough to read prices, and that the Mac's sound is on.

```
ok    iPhone Mirroring is open
ok    Screen Recording is allowed
ok    Accessibility is allowed
FAIL  No connection screen is showing
      iPhone Mirroring shows iPhone Not Found. Run the connect command, or bring the phone near and lock it.
FAIL  The capture is wide enough to read
      The capture is 318 pixels wide, and prices are misread below 400. In iPhone Mirroring choose View, then Larger.
ok    The Mac's sound is on
```

Every check runs even when one fails, and the command ends with an error if any did. The connection check can only say that no connection screen is in the way. It cannot prove the phone itself is showing. When nothing could be captured, one check says so instead of those two.

### Tap

Both numbers are fractions of the mirroring window from 0 to 1, measured from its top left, so the margin around the phone counts. The tap uses the real mouse pointer, so the pointer moves. Take a capture afterwards to see whether it landed.

### Connect

iPhone Mirroring drops the phone now and then and shows a connection screen instead. Connect reads that screen and acts on it.

- On Timed Out, Unlock Your iPhone and iPhone in Use it taps Connect.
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

A run reads what to watch for from a JSON file. [config.example.json](config.example.json) is one to start from. Keep your own as `config.json`, which git ignores.

```json
{
  "watchList": [
    {
      "item": "iPhone 17 Pro Max",
      "afterVoucherPrice": { "lowest": 70000, "highest": 78000 },
      "specialVoucherSaving": { "lowest": 5000 }
    },
    {
      "item": "MacBook Air",
      "afterVoucherPrice": { "lowest": 60000, "highest": 80000 }
    }
  ],
  "secondsBetweenPasses": 60,
  "timeLimitMinutes": 120,
  "alarmSound": "/Users/me/Music/siren.mp3",
  "runLog": "/Users/me/bot-voucher.log",
  "startTime": "23:59:30"
}
```

- `watchList` holds the target items, checked in this order.
- `item` is part of the product name. Give enough of it to tell it from its neighbours.
- `afterVoucherPrice` is required. It is the range, in pesos, that the price marked After Voucher has to be in.
- `specialVoucherSaving` can be left out. When set, the saving of the special voucher has to be in that range too.
- A range has a `lowest`, a `highest`, or both. Give a `lowest` when you can. A case or a sleeve with a similar name costs far less, and a lowest amount keeps it from being a match.
- `secondsBetweenPasses` is the pace, 60 unless set.
- `timeLimitMinutes` is how long a run may last, 120 unless set.
- `alarmSound` is a sound file to ring. Left out, the bot rings its own alarm.
- `runLog` is the file the run log is kept in, `bot-voucher.log` unless set.
- `startTime` is the time of day a run waits for before it starts watching. Left out, a run starts at once.

A shop voucher range is refused for now, because the bot cannot read shop vouchers yet.

## How fast it is

Reading a capture takes about 100 milliseconds on the Mac this was built on, so a pass spends nearly all its time waiting for the phone.

- The bot looks at the phone every half second while it waits for a screen, and goes on the moment the screen shows. It gives up after 10 seconds.
- A product page that shows is still given 2.5 seconds before its amounts are read, because a price can show up after its page.
- A pass that finds no match, and whose screens show at once, waits 3.5 seconds in all. With fixed waits it was 6.
- A run remembers the place of each target item in the cart. The next pass goes to the top and from there to the place in one scroll, instead of walking down half a screen at a time.
- A capture that has not changed since the last look is not read again.

These numbers come from the tests, where time is handed in. They have not been timed on a real phone yet.

## Tests

`swift test` runs the tests. They read saved captures through a recorded phone, with time and the alarm handed in, so they need no phone, make no sound and do not wait.

## Plans

Each feature starts with a plan in [docs/specs](docs/specs). The latest are [faster passes](docs/specs/0006-faster-passes.md), [the run log](docs/specs/0007-run-log.md) and [the start time](docs/specs/0008-start-time.md).

## A warning

Shopee treats bots as against its terms, and an account that uses one can be limited or suspended. Use it on your own account and at your own risk.
