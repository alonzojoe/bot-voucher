# Watch a list of items and sound an alarm on a match

Spec: GitHub issue 24.

## Problem

Shopee puts a special voucher on an item for 59 minutes at a time. It has no claim button. Shopee applies it by itself, and the product page then shows a lower price marked After Voucher. The user only wants to hear about it when that price falls inside a range they chose, and they watch several items, not one.

The bot as planned watched one target item for a voucher named by its text, and expected a claim button to tap.

## Solution

The config holds a watch list. Each target item has a range for its after-voucher price, and can have a range for the saving of a special voucher.

A run goes round the watch list, one target item a minute. It finds the item in the cart, opens its product page, reads the after-voucher price and the saving, and goes back. When every range set for the item holds, that is a match. The Mac shows a notification and rings an alarm until the user presses Return. The matched item then rests for 60 minutes while the run carries on.

The bot never buys.

## Decisions

- Prices and savings are in pesos. A saving written short, such as 1.669K, is read as 1,669.
- The after-voucher price range is required for every target item. The saving ranges are optional. A range can leave out its lowest or its highest, but not both.
- A page with no after-voucher price is never a match.
- A match needs two captures that give the same price and the same saving.
- The alarm is handed to the run, as the phone and time are, so a test can stand in for it.
- The alarm rings on the Mac. The bot ships its own sound, and a sound file named in the config replaces it.
- The phone gains a scroll, next to capture and tap.
- A run looks at most 10 screens down the cart for an item.
- A run taps only a target item in the cart, the back arrow of a product page, and the button of a connection screen. It never taps the bottom bar of a product page.
- A capture narrower than 400 pixels is refused, because digits were misread at 318 and read the same three times at 410.
- A config that sets a shop voucher range is refused, until a real capture of a shop voucher exists.
- Unlock Your iPhone and iPhone in Use are connection screens.

## Tests

Whole runs are driven through three seams: the recorded phone, time handed in, and a stand-in alarm. They check what the alarm was told, which taps and scrolls were made, and how the run ended. Every run test checks that no tap landed in the bottom bar of a product page.

The real sound, the notification, the Return key and the scroll on the real phone are checked by hand.

## Not in this change

- Buying, checkout and Place Order.
- Reading a shop voucher.
- Claiming a voucher that has a claim button.
- Searching the cart, or looking further than 10 screens down.
- An alarm on the phone or through an outside service.

## Changed while building

- The bot taps the name of a target item in the cart, where it reads it, and not its image. The name's place comes from the screen itself, and the image has no text to aim at.
- A match leaves the product page open while the alarm rings and after, so the user finds the deal on the screen. The next pass closes it.
- A pass looks at the screen the cart is on first, and only goes to the top of the cart when the item is not named there.
- The command that judges one product page is called match. Check is the glossary's word for what doctor does.
- The alarm also rings when the match command finds a match, which is the way to hear it before a run.
- A scroll command was added, to try a scroll on the real phone by hand.
- A stop posts a notification with its reason, since the user may not be looking at the terminal.
- A dot before exactly three digits in a price is read as a thousands comma that came out wrong.
- With no keyboard to answer it, the alarm rings for a minute instead of stopping at once.

## How it has held up

Seen on the real phone on 30 December 2026, before it was picked up and iPhone Mirroring dropped it:

- A tap on Connect at Unlock Your iPhone brought the phone up in about 6 seconds.
- A tap on the cart icon of a product page opened the cart, so taps reach the phone.
- A scroll moved a product page by about as many pixels as the wheel was turned.
- At 318 pixels wide a saving of 1.669K was once read as 1.869K. After View, Larger the capture is 410 wide and three reads in a row agreed.
- The product page in the fixtures is a real one. It reads as 81,821 pesos after voucher, a saving of 1,669 and 1 Hour left.

Tried by hand on the Mac:

- The match command on the real capture said no match for a range the price is outside, said that no target item is named for another item, and rang the alarm for a range the price is inside.
- Whether the alarm was heard is for the user to say. The sound started without an error.
- With no keyboard attached, the alarm was still ringing after 3 seconds.
- A run started with the phone away ended with iPhone Mirroring is not available, stuck on iPhone Camera in Use, and a notification.
- Doctor passed its sound check with the sound on. It was not tried with the Mac muted.

Not yet seen on the real phone, because it could not be got back:

- A tap on an item's name in the cart opening its product page.
- The back arrow, which is tapped at a fixed place taken from one capture.
- A scroll of the cart, and going to its top by scrolling 10 screens up.
- A whole run with a real match.
- The three waits, 3 seconds to open a screen, 1 to scroll and 1 between reads, are guesses.

Known limits:

- The cart that names a target item in the tests is drawn. The real cart capture has every product covered, since the repo is public.
- No capture of a verification screen exists. A screen the bot does not know is never tapped, and after three in a row the run stops, but nothing names it as a verification screen.
- A target item is found by part of its name, and the shortest name that holds the words wins. An accessory named after the product can be taken for it, which a lowest amount in the range guards against.
- Two target items with the same name share one rest.
- Keeping the Mac awake and the notification are not covered by a test.

The code review found that a verification screen showing up while the cart was scrolled would have been scrolled too, that an earlier Return or a closed keyboard silenced the alarm at once, and that a comma read as a dot turned a price into a match. All three were fixed with a test or a check by hand.
