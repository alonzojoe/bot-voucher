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
