# Bot Voucher

A bot that watches one item in the user's Shopee cart and claims a voucher for it the moment Shopee offers one.

## Language

**Target Item**:
The one product in the Shopee cart that a run watches, named by part of its product name.
_Avoid_: Item #1, first item, product

**Target Voucher**:
The voucher a run waits for on the target item's product page, named by its text, such as `₱100 off`.
_Avoid_: Promo, coupon, discount

**Pass**:
One trip from the cart to the target item's product page and back, looking for the target voucher.
_Avoid_: Refresh, poll, attempt, loop

**Pace**:
The wait between one pass and the next.
_Avoid_: Interval, delay, refresh rate

**Run**:
One session of the bot from start to end: a series of passes that ends in a claim or a stop.
_Avoid_: Session, job

**Claim**:
Taking the target voucher on the product page, confirmed by Shopee showing it as claimed.
_Avoid_: Grab, collect, redeem

**Stop**:
The end of a run without a claim, always with a reason: time is up, a verification screen, the target item is gone or sold out, a screen that cannot be read, iPhone Mirroring not being available, or a missing macOS permission.
_Avoid_: Abort, crash, exit

**Verification Screen**:
Any Shopee screen that asks the user to prove who they are, such as a captcha, a one-time code, a login or a PIN.
_Avoid_: Captcha, as the name for all of them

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
