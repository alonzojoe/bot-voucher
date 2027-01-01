# Bot Voucher

A bot that watches items in the user's Shopee cart and sounds an alarm the moment Shopee offers one at a price the user chose.

## Language

**Watch List**:
The target items a run checks, in the order the user wrote them.
_Avoid_: Targets, wishlist, items to check

**Target Item**:
One product in the watch list, named by part of its product name, with the ranges that make it a match.
_Avoid_: Item #1, first item, product

**Special Voucher**:
A price deal Shopee puts on a product for a short time and applies by itself. It has no claim button.
_Avoid_: Promo, flash deal, special

**Shop Voucher**:
A voucher offered by the shop that sells the product.
_Avoid_: Seller voucher, store coupon

**Saving**:
How many pesos a voucher takes off the price.
_Avoid_: Discount, voucher amount

**After-Voucher Price**:
What the product page says the user pays once its vouchers are applied.
_Avoid_: Final price, discounted price

**Match**:
A target item whose after-voucher price and savings are all inside the ranges set for it.
_Avoid_: Hit, target met

**Verdict**:
What the bot makes of a target item's product page: a match, no match, or two reads that differ.
_Avoid_: Result, outcome

**Rest**:
The hour a target item is left alone after a match, so that one special voucher does not ring twice.
_Avoid_: Cooldown, snooze

**Alarm**:
The sound and the notification on the Mac that tell the user about a match, until the user answers.
_Avoid_: Alert, ping

**Pass**:
One trip from the cart to a target item's product page and back, to see whether it is a match.
_Avoid_: Refresh, poll, attempt, loop

**Look**:
One capture of the phone and the reading of it.
_Avoid_: Poll, check, scan

**Place**:
How far down the cart a target item was last found, in screens from the top.
_Avoid_: Position, offset, index

**Pace**:
The wait between one pass and the next.
_Avoid_: Interval, delay, refresh rate

**Run**:
One session of the bot from start to end: passes round the watch list, with an alarm on every match, until a stop.
_Avoid_: Session, job

**Claim**:
Taking a voucher that has a claim button, confirmed by Shopee showing it as claimed. A special voucher is never claimed.
_Avoid_: Grab, collect, redeem

**Stop**:
The end of a run, always with a reason: time is up, a verification screen, no target item found in the cart, a screen that cannot be read, iPhone Mirroring not being available, or a missing macOS permission.
_Avoid_: Abort, crash, exit

**Verification Screen**:
Any Shopee screen that asks the user to prove who they are, such as a captcha, a one-time code, a login or a PIN.
_Avoid_: Captcha, as the name for all of them

**Start Time**:
The time of day a run waits for before it starts watching. One that has passed today means tomorrow.
_Avoid_: Schedule, timer, delay

**Run Log**:
The file that keeps a line, with its date and time, for everything a run or the connect command did.
_Avoid_: Logfile, history, journal

**Capture**:
A saved picture of the phone's screen as the bot sees it.
_Avoid_: Screenshot, frame

**Redact**:
Covering part of a capture so that it can no longer be read, before the capture is kept.
_Avoid_: Blur, censor, mask

**Connection Screen**:
A screen iPhone Mirroring shows by itself when the phone is not being mirrored, such as Timed Out or iPhone Not Found, or the empty window it shows while it connects.
_Avoid_: Error screen, disconnect screen

**Check**:
One thing doctor looks at before a run. It passes, or it fails with advice on what to do.
_Avoid_: Test, diagnostic
